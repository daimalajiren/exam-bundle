"""零框架 WSGI 入口；python app.py 用于开发，正式部署使用 Waitress。"""
import argparse
import contextlib
from email.parser import BytesParser
from email.policy import default
import hashlib
from http import HTTPStatus
from http.cookies import SimpleCookie
import io
import json
import logging
import os
from pathlib import Path
import threading
import time
import traceback
from urllib.parse import parse_qs, quote
from wsgiref.simple_server import WSGIServer, WSGIRequestHandler, make_server
from socketserver import ThreadingMixIn
from core import Store, BusinessError, require, BASE

LOG=logging.getLogger('exam')

class App:
    def __init__(self, root=None):
        self.store=Store(root or os.environ.get('EXAM_DATA',str(BASE/'data')))

    def __call__(self, env, respond):
        headers=[('X-Content-Type-Options','nosniff'),('Cache-Control','no-store'),
                 ('X-Frame-Options','DENY'),('Referrer-Policy','same-origin'),
                 ('Content-Security-Policy',"default-src 'self'; script-src 'self'; style-src 'self'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'")]
        code=200; body=b''; ctype='application/json; charset=utf-8'; delivered=None
        try:
            method=env['REQUEST_METHOD']; path=env.get('PATH_INFO','/')
            ip=env.get('REMOTE_ADDR','127.0.0.1')  # 故意忽略 X-Forwarded-For，避免伪造。
            cookies=SimpleCookie(); cookies.load(env.get('HTTP_COOKIE',''))
            token=cookies['exam_session'].value if 'exam_session' in cookies else ''
            query={k:v[-1] for k,v in parse_qs(env.get('QUERY_STRING','')).items()}
            if method=='GET' and path in ('/','/static/app.js','/static/style.css'):
                name={'/':'index.html','/static/app.js':'app.js','/static/style.css':'style.css'}[path]
                body=(BASE/'static'/name).read_bytes()
                ctype={'index.html':'text/html; charset=utf-8','app.js':'text/javascript; charset=utf-8','style.css':'text/css; charset=utf-8'}[name]
            elif method=='GET' and path=='/api/state':
                body=json.dumps(self.store.dashboard(token,ip,query),ensure_ascii=False).encode()
            elif method=='POST' and path in ('/api/login','/api/action'):
                ctype_in=env.get('CONTENT_TYPE',''); length=int(env.get('CONTENT_LENGTH') or 0)
                require(0<length<=101*1024*1024,'请求体为空或超过101MiB',413)
                # 限制内存请求体；生产服务器还应限制并发及请求超时。
                raw=env['wsgi.input'].read(length)
                require(len(raw)==length,'上传中断，请重试')
                upload=None
                if ctype_in.startswith('application/json'):
                    require(length<=65536,'JSON 请求不能超过64KiB',413)
                    data=json.loads(raw)
                elif ctype_in.startswith('multipart/form-data'):
                    msg=BytesParser(policy=default).parsebytes(('Content-Type: '+ctype_in+'\r\nMIME-Version: 1.0\r\n\r\n').encode()+raw)
                    require(msg.is_multipart(),'上传格式错误')
                    data={}
                    for part in msg.iter_parts():
                        key=part.get_param('name',header='content-disposition')
                        value=part.get_payload(decode=True) or b''
                        if part.get_filename() is not None:
                            require(upload is None and key=='file','每次只允许上传一个文件')
                            upload=(part.get_filename(),value)
                        else:
                            require(len(value)<=8192,'表单字段过长')
                            data[key]=value.decode('utf-8')
                else: raise BusinessError('不支持的请求格式',415)
                require(isinstance(data,dict),'请求数据必须为对象')
                if path=='/api/login':
                    # JSON 自定义请求头和同源校验阻止跨站登录请求。
                    require(ctype_in.startswith('application/json') and env.get('HTTP_X_EXAM_REQUEST')=='1','登录请求无效',403)
                    new_token=self.store.login(data,ip,token)
                    secure='; Secure' if env.get('wsgi.url_scheme')=='https' else ''
                    headers.append(('Set-Cookie',f'exam_session={new_token}; Path=/; HttpOnly; SameSite=Strict; Max-Age=43200'+secure))
                    result={'ok':True}
                else:
                    result={'ok':True,**self.store.action(None,data,upload,token,ip)}
                    if data.get('op') in ('logout','password'):
                        headers.append(('Set-Cookie','exam_session=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0'))
                body=json.dumps(result,ensure_ascii=False).encode()
            elif method=='GET' and path=='/api/download':
                ident=int(query['id']); kind=query['kind']
                name,body,ctype=self.store.download(token,ip,kind,ident)
                headers.append(('Content-Disposition',"attachment; filename=download; filename*=UTF-8''"+quote(name)))
                if kind=='archive': delivered=ident
            else: raise BusinessError('页面不存在',404)
        except BusinessError as exc:
            code=exc.status; body=json.dumps({'error':str(exc)},ensure_ascii=False).encode()
        except (ValueError,TypeError,KeyError,UnicodeError):
            code=400; body=json.dumps({'error':'输入格式错误，请检查编号、时间或数据格式'},ensure_ascii=False).encode()
        except Exception as exc:
            import sqlite3
            if isinstance(exc,sqlite3.IntegrityError):
                code=409; body=json.dumps({'error':'数据重复或状态冲突，请刷新后重试'},ensure_ascii=False).encode()
            else:
                LOG.exception('request failed')
                code=500; body=json.dumps({'error':'服务器处理失败，请联系管理员查看日志'},ensure_ascii=False).encode()
        is_file=hasattr(body,'read')
        if is_file:
            body.seek(0,2); size=body.tell(); body.seek(0)
        else: size=len(body)
        headers.extend([('Content-Type',ctype),('Content-Length',str(size))])
        respond(f'{code} {HTTPStatus(code).phrase}',headers)
        if delivered is not None:
            return self.transmit(body,delivered)
        return [body]

    def transmit(self,body,eid):
        try:
            if hasattr(body,'read'):
                while True:
                    chunk=body.read(65536)
                    if not chunk: break
                    yield chunk
            else:
                for offset in range(0,len(body),65536): yield body[offset:offset+65536]
            self.store.delivered(eid)
        finally:
            if hasattr(body,'close'): body.close()
        # 客户端中断、迭代器未结束时不标记；仍须主考教师明确确认已保存。

    def scheduler(self, stop):
        while not stop.is_set():
            try:
                self.store.tick()
                with contextlib.closing(self.store.connect()) as db: period=self.store.settings(db)['period']
            except Exception:
                LOG.exception('scheduler failed'); period=5
            stop.wait(period)

class ThreadedServer(ThreadingMixIn, WSGIServer):
    daemon_threads=True
    request_queue_size=512

class QuietHandler(WSGIRequestHandler):
    def log_message(self, fmt, *args):
        LOG.info('%s %s',self.client_address[0],fmt%args)

def create_app(root=None):
    app=App(root)
    stop=threading.Event()
    thread=threading.Thread(target=app.scheduler,args=(stop,),daemon=True)
    thread.start()
    app.stop_event=stop
    return app

if __name__=='__main__':
    parser=argparse.ArgumentParser(description='上机考试管理系统')
    parser.add_argument('--host',default='127.0.0.1'); parser.add_argument('--port',type=int,default=8080)
    parser.add_argument('--data',default=str(BASE/'data'))
    parser.add_argument('--production',action='store_true')
    args=parser.parse_args()
    logging.basicConfig(level=logging.INFO,format='%(asctime)s %(levelname)s %(message)s')
    application=create_app(args.data)
    print(f'上机考试管理系统 http://{args.host}:{args.port}  数据目录: {args.data}',flush=True)
    try:
        if args.production:
            try: from waitress import serve
            except ImportError: raise SystemExit('请先执行 python -m pip install -r requirements.txt')
            serve(application,host=args.host,port=args.port,threads=32,max_request_body_size=106000000,channel_timeout=60)
        else:
            with make_server(args.host,args.port,application,server_class=ThreadedServer,handler_class=QuietHandler) as server:
                server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        application.stop_event.set()
