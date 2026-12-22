"""真实回环 HTTP 验证：独立源 IP，维持学生会话，同时提交并逐文件反查。
仅操作临时目录，不使用真实考试数据。Linux 原生运行；Windows 可用 WSL。
"""
import concurrent.futures
import hashlib
import http.client
import io
import json
from pathlib import Path
import platform
import statistics
import sys
import tempfile
import threading
import time
from wsgiref.simple_server import make_server
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from app import App,ThreadedServer,WSGIRequestHandler
from test_system import Client

class Silent(WSGIRequestHandler):
    def log_message(self,*args):pass
    def handle(self):
        self.request.settimeout(120)
        super().handle()

class NetworkClient(Client):
    def request(self,path,method='GET',data=None,raw=None,ctype='application/json',extra=None):
        body=raw if raw is not None else json.dumps(data).encode() if data is not None else b''
        conn=http.client.HTTPConnection('127.0.0.1',self.app,timeout=120,source_address=(self.ip,0))
        conn.request(method,path,body,{'Content-Type':ctype,'Cookie':self.cookie,'X-Exam-Request':'1'})
        resp=conn.getresponse();raw=resp.read();cookie=resp.getheader('Set-Cookie')
        if cookie:self.cookie=cookie.split(';')[0]
        content=json.loads(raw) if (resp.getheader('Content-Type') or '').startswith('application/json') else raw
        code=resp.status;conn.close();return code,content

def run(students=501,simultaneous=200,payload_size=65536):
    with tempfile.TemporaryDirectory() as temp:
        app=App(temp)
        server=make_server('127.0.0.1',0,app,server_class=ThreadedServer,handler_class=Silent)
        thread=threading.Thread(target=server.serve_forever,daemon=True);thread.start()
        try:
            port=server.server_port;admin=NetworkClient(port)
            assert admin.login()[0]==200
            assert admin.action('user_save',username='teacher',name='压力测试教师',password='Teacher123',is_admin=False)[0]==200
            teacher=NetworkClient(port);assert teacher.login('teacher','teacher','Teacher123')[0]==200
            code,res=teacher.action('exam_create',name='临时性能测试',start=time.time(),auto=False);assert code==200;eid=res['id']
            roster='学号,姓名,班级\n'+''.join(f'{i:06},学生{i},测试班\n' for i in range(students))
            assert teacher.upload('roster',eid,'students.csv',roster.encode())[0]==200
            assert teacher.action('start',exam=eid)[0]==200
            clients=[NetworkClient(port,f'127.20.{i//250}.{i%250+1}') for i in range(students)]
            def signin(pair):
                i,c=pair;start=time.perf_counter();code,_=c.login('student',f'{i:06}',f'学生{i}');return code,time.perf_counter()-start
            started=time.perf_counter()
            with concurrent.futures.ThreadPoolExecutor(64) as pool: logins=list(pool.map(signin,enumerate(clients)))
            login_secs=time.perf_counter()-started
            assert all(c==200 for c,_ in logins),logins
            with concurrent.futures.ThreadPoolExecutor(64) as pool: states=list(pool.map(lambda c:c.state()['user'] is not None,clients))
            assert all(states)
            gate=threading.Barrier(simultaneous)
            def submit(i):
                gate.wait(timeout=60);start=time.perf_counter()
                payload=(f'student:{i}\n'.encode()*((payload_size//len(f'student:{i}\n'.encode()))+1))[:payload_size]
                code,res=clients[i].upload('submit',eid,'answer.txt',payload)
                return code,time.perf_counter()-start,hashlib.sha256(payload).hexdigest()
            start=time.perf_counter()
            with concurrent.futures.ThreadPoolExecutor(simultaneous) as pool: submissions=list(pool.map(submit,range(simultaneous)))
            submit_secs=time.perf_counter()-start
            assert all(c==200 for c,_,_ in submissions),submissions
            def verify(i):
                fs=clients[i].state()['files'];assert len(fs)==1
                code,content=clients[i].download('file',fs[0]['id'])
                return code==200 and len(content)==payload_size and hashlib.sha256(content).hexdigest()==submissions[i][2]==fs[0]['sha256']
            with concurrent.futures.ThreadPoolExecutor(64) as pool: verified=list(pool.map(verify,range(simultaneous)))
            assert all(verified)
            with app.store.connect() as db:
                sessions=db.execute("SELECT COUNT(*) FROM sessions WHERE role='student'").fetchone()[0]
                bound=db.execute('SELECT COUNT(DISTINCT ip) FROM students WHERE exam=?',(eid,)).fetchone()[0]
                count,total=db.execute('SELECT COUNT(*),SUM(size) FROM files').fetchone()
            assert sessions==students==bound and count==simultaneous and total==simultaneous*payload_size
            times=sorted(t for _,t,_ in submissions)
            return dict(environment=dict(python=platform.python_version(),platform=platform.system(),server='Threaded WSGI development server',network='local loopback, distinct source IPs',upload_bytes=payload_size),student_sessions=sessions,distinct_bound_ips=bound,login_workers=64,login_seconds=round(login_secs,3),simultaneous_submitters=simultaneous,submission_success=count,verified_downloads=sum(verified),total_file_bytes=total,submit_wall_seconds=round(submit_secs,3),latency_mean_ms=round(statistics.mean(times)*1000,2),latency_p95_ms=round(times[int(len(times)*.95)-1]*1000,2),latency_max_ms=round(max(times)*1000,2),limitation='One burst on loopback with 64KiB per upload; not a sustained LAN/production capacity certification')
        finally:
            server.shutdown();server.server_close()

if __name__=='__main__':
    result=run();print(json.dumps(result,ensure_ascii=False,indent=2))
    if len(sys.argv)>1:Path(sys.argv[1]).write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
