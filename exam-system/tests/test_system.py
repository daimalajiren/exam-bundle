"""可重复执行的业务及 WSGI 集成测试，不依赖网络或额外测试框架。"""
import concurrent.futures
import hashlib
import io
import json
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest.mock import patch
import zipfile
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from app import App
from core import BusinessError

class Client:
    def __init__(self,app,ip='127.0.0.1'):
        self.app=app; self.ip=ip; self.cookie=''; self.csrf=''
    def request(self,path,method='GET',data=None,raw=None,ctype='application/json',extra=None):
        route,_,query=path.partition('?')
        body=raw if raw is not None else json.dumps(data).encode() if data is not None else b''
        env={'REQUEST_METHOD':method,'PATH_INFO':route,'QUERY_STRING':query,'REMOTE_ADDR':self.ip,'CONTENT_TYPE':ctype,'CONTENT_LENGTH':str(len(body)),'wsgi.input':io.BytesIO(body),'HTTP_COOKIE':self.cookie,'wsgi.url_scheme':'http','HTTP_X_EXAM_REQUEST':'1'}
        env.update(extra or {})
        meta={}
        def respond(code,headers):meta.update(code=int(code.split()[0]),headers=dict(headers))
        iterable=self.app(env,respond)
        try: content=b''.join(iterable)
        finally:
            if hasattr(iterable,'close'):iterable.close()
        if 'Set-Cookie' in meta['headers']:self.cookie=meta['headers']['Set-Cookie'].split(';')[0]
        parsed=json.loads(content) if meta['headers']['Content-Type'].startswith('application/json') else content
        return meta['code'],parsed
    def state(self,path=''):
        code,data=self.request('/api/state'+path)
        if code!=200:raise AssertionError(data)
        self.csrf=data.get('user',{}).get('csrf','') if data.get('user') else ''
        return data
    def login(self,role='admin',username='admin',password='admin'):
        code,data=self.request('/api/login','POST',dict(role=role,username=username,password=password))
        if code==200:self.state()
        return code,data
    def action(self,op,**kw):return self.request('/api/action','POST',dict(op=op,csrf=self.csrf,**kw))
    def upload(self,op,eid,name,content):
        boundary='test-boundary-847391'
        parts=[]
        for k,v in dict(op=op,exam=eid,csrf=self.csrf).items():parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
        parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{name}"\r\nContent-Type: application/octet-stream\r\n\r\n'.encode()+content+f'\r\n--{boundary}--\r\n'.encode())
        return self.request('/api/action','POST',raw=b''.join(parts),ctype='multipart/form-data; boundary='+boundary)
    def download(self,kind,eid):return self.request(f'/api/download?kind={kind}&id={eid}')

class SystemTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory(); self.app=App(self.tmp.name)
        self.admin=Client(self.app); self.assertEqual(self.admin.login()[0],200)
        r=self.admin.action('user_save',username='teacher',name='主考教师',password='Teacher123',is_admin=False)
        self.assertEqual(r[0],200)
        self.t=Client(self.app);self.assertEqual(self.t.login('teacher','teacher','Teacher123')[0],200)
        self.teacher_id=self.t.state()['user']['id']
    def tearDown(self):self.tmp.cleanup()
    def new_exam(self,**kw):
        code,d=self.t.action('exam_create',name='程序设计考试',start=time.time(),auto=False,**kw)
        self.assertEqual(code,200);return d['id']
    def add(self,eid,n='001',name='张三'):
        self.assertEqual(self.t.action('student_save',exam=eid,number=n,name=name,class_name='计科一班')[0],200)
    def started(self):
        e=self.new_exam();self.add(e);self.assertEqual(self.t.action('start',exam=e)[0],200);return e
    def student(self,ip='127.0.0.2',n='001',name='张三'):
        c=Client(self.app,ip);self.assertEqual(c.login('student',n,name)[0],200);return c
    def test_full_exam_archive_clean_delete(self):
        e=self.new_exam();self.add(e)
        self.assertEqual(self.t.upload('paper',e,'试卷.txt','完成程序'.encode())[0],200)
        self.assertEqual(self.t.action('start',exam=e)[0],200)
        s=self.student(); self.assertEqual(s.download('paper',e)[1],'完成程序'.encode())
        self.assertEqual(s.upload('submit',e,'main.py',b'print(1)')[0],200)
        self.assertEqual(s.upload('submit',e,'main.py',b'print(2)')[0],200)
        files=s.state()['files']; self.assertEqual(len(files),1)
        self.assertEqual(s.download('file',files[0]['id'])[1],b'print(2)')
        self.assertEqual(self.t.action('notice_add',exam=e,body='请及时提交')[0],200)
        self.assertEqual(s.state()['notices'][0]['body'],'请及时提交')
        self.assertEqual(self.t.action('close',exam=e)[0],200)
        self.assertEqual(s.upload('submit',e,'late.txt',b'x')[0],401)
        self.assertIsNone(s.state()['user']); self.assertEqual(s.login('student','001','张三')[0],403)
        self.assertEqual(self.admin.action('clean',exam=e)[0],409)
        self.assertEqual(self.admin.download('archive',e)[0],403)
        code,content=self.t.download('archive',e);self.assertEqual(code,200)
        with zipfile.ZipFile(io.BytesIO(content)) as z:
            names=z.namelist(); f=next(x for x in names if x.endswith('main.py'));self.assertEqual(z.read(f),b'print(2)')
            manifest=json.loads(z.read('校验清单.json'));self.assertEqual(manifest[0]['sha256'],hashlib.sha256(b'print(2)').hexdigest())
        self.assertEqual(self.admin.action('clean',exam=e)[0],409)
        self.assertEqual(self.t.action('confirm_backup',exam=e)[0],200)
        self.assertEqual(self.t.action('clean',exam=e)[0],403)
        self.assertEqual(self.admin.action('clean',exam=e)[0],200)
        self.assertFalse(list((Path(self.tmp.name)/'uploads').glob('*')))
        self.assertEqual(self.admin.action('exam_delete',exam=e)[0],200)
    def test_ip_both_directions_unlock_revokes_session(self):
        e=self.started();self.add(e,'002','李四');s=self.student()
        other=Client(self.app,'127.0.0.3');self.assertEqual(other.login('student','001','张三')[0],403)
        same=Client(self.app,'127.0.0.2');self.assertEqual(same.login('student','002','李四')[0],403)
        sid=self.t.state('?exam='+str(e))['students'][0]['id']
        self.assertEqual(self.t.action('unlock',exam=e,id=sid)[0],200)
        self.assertEqual(s.upload('submit',e,'a.txt',b'x')[0],401)
        self.assertEqual(other.login('student','001','张三')[0],200)
        self.assertEqual(same.login('student','002','李四')[0],200)
    def test_binding_ignores_forged_proxy_header(self):
        e=self.started();s=self.student()
        code,_=s.request('/api/state',extra={'HTTP_X_FORWARDED_FOR':'8.8.8.8'})
        self.assertEqual(code,200);self.assertEqual(s.state()['user']['ip'],'127.0.0.2')
    def test_only_one_exam_and_manual_time_threshold(self):
        e=self.started(); e2=self.new_exam()
        self.assertEqual(self.t.action('start',exam=e2)[0],409)
        self.assertEqual(self.t.action('close',exam=e)[0],200)
        self.assertEqual(self.t.action('exam_edit',exam=e2,name='远期考试',start=time.time()+86400,auto=False)[0],200)
        self.assertEqual(self.t.action('start',exam=e2)[0],409)
    def test_auto_start_and_conflict_queue(self):
        e=self.new_exam();e2=self.new_exam()
        for eid in [e,e2]:self.t.action('exam_edit',exam=eid,name='自动考试',start=time.time()-5,auto=True)
        self.app.store.tick(); self.assertEqual(self.t.state()['active']['id'],e)
        self.t.action('close',exam=e);self.app.store.tick();self.assertEqual(self.t.state()['active']['id'],e2)
    def test_roster_import_atomic_and_leading_zero(self):
        e=self.new_exam();raw='学号,姓名,班级\n0001,王五,计科一班\n0002,赵六,计科一班\n'.encode('utf-8-sig')
        self.assertEqual(self.t.upload('roster',e,'名单.csv',raw)[0],200)
        students=self.t.state('?exam='+str(e))['students'];self.assertEqual(students[0]['number'],'0001')
        bad='学号,姓名,班级\n0003,新增,一班\n0004,,一班\n'.encode()
        self.assertEqual(self.t.upload('roster',e,'bad.csv',bad)[0],400)
        self.assertEqual(self.t.state('?exam='+str(e))['count'],2)
    def test_file_bounds_traversal_and_separation(self):
        e=self.started(); self.add(e,'002','李四');s=self.student();s2=self.student('127.0.0.3','002','李四')
        conf=dict(period=5,page_size=20,threshold=15,min_bytes=1,max_bytes=4,teacher_cleanup=False)
        self.assertEqual(self.admin.action('config',**conf)[0],200)
        for payload,code in [(b'',400),(b'a',200),(b'abcd',200),(b'abcde',400)]:self.assertEqual(s.upload('submit',e,'answer.txt',payload)[0],code)
        self.assertEqual(s.upload('submit',e,'../evil.txt',b'a')[0],400)
        self.assertEqual(s2.upload('submit',e,'answer.txt',b'B')[0],200)
        f=s.state()['files'][0]; self.assertEqual(s2.download('file',f['id'])[0],403)
        self.assertEqual(s.download('file',f['id'])[1],b'abcd')
    def test_permissions_csrf_and_teacher_monitor(self):
        e=self.started();s=self.student()
        self.assertEqual(s.action('close',exam=e)[0],403)
        self.assertEqual(s.action('user_save',username='x',name='x',password='abcdefgh')[0],403)
        original=self.t.csrf;self.t.csrf='bad';self.assertEqual(self.t.action('close',exam=e)[0],403);self.t.csrf=original
        self.admin.action('user_save',username='monitor',name='监考',password='Monitor123',is_admin=False)
        mon=Client(self.app);self.assertEqual(mon.login('teacher','monitor','Monitor123')[0],200)
        self.assertEqual(mon.action('notice_add',exam=e,body='监考通知')[0],200)
        self.assertEqual(mon.action('close',exam=e)[0],403)
        self.t.action('close',exam=e); self.assertEqual(mon.action('notice_add',exam=e,body='迟到通知')[0],409)
    def test_bootstrap_invalidated_and_password_change(self):
        self.admin.action('user_save',id=self.teacher_id,username='teacher',name='主考',password='',is_admin=True)
        self.assertIsNone(self.admin.state()['user'])
        self.assertEqual(self.admin.login()[0],401)
        self.assertEqual(self.t.login('admin','teacher','Teacher123')[0],200)
        self.assertEqual(self.t.action('password',old='wrong',new='Next12345')[0],400)
        self.assertEqual(self.t.action('password',old='Teacher123',new='Next12345')[0],200)
        self.assertIsNone(self.t.state()['user']);self.assertEqual(self.t.login('teacher','teacher','Next12345')[0],200)
    def test_query_pagination_and_rate_limit(self):
        e=self.new_exam();
        for i in range(25):self.add(e,str(i).zfill(3),'同学'+str(i))
        data=self.t.state('?exam='+str(e)+'&page=2');self.assertEqual(len(data['students']),5)
        data=self.t.state('?exam='+str(e)+'&q=024');self.assertEqual(data['count'],1)
        for _ in range(15):self.assertEqual(Client(self.app,'127.0.0.9').login('teacher','bad','bad')[0],401)
        self.assertEqual(Client(self.app,'127.0.0.9').login('teacher','bad','bad')[0],429)
    def test_state_survives_restart(self):
        e=self.started();s=self.student();s.upload('submit',e,'answer.txt',b'persist')
        restarted=App(self.tmp.name);c=Client(restarted,s.ip);c.cookie=s.cookie
        self.assertEqual(c.state()['files'][0]['name'],'answer.txt')
    def test_concurrent_logins_cannot_share_ip(self):
        e=self.started();self.add(e,'002','李四')
        with concurrent.futures.ThreadPoolExecutor(2) as pool:
            results=list(pool.map(lambda pair:Client(self.app,'127.0.0.8').login('student',*pair)[0],[('001','张三'),('002','李四')]))
        self.assertEqual(sorted(results),[200,403])

    def test_xls_import_preserves_text_student_number(self):
        try: import xlrd
        except ImportError: self.skipTest('安装 requirements.txt 后可运行 XLS 测试')
        e=self.new_exam();raw=(Path(__file__).parent/'fixtures'/'roster.xls').read_bytes()
        self.assertEqual(self.t.upload('roster',e,'roster.xls',raw)[0],200)
        data=self.t.state('?exam='+str(e));self.assertEqual(data['students'][0]['number'],'0009')
    def test_gbk_csv_duplicates_skipped(self):
        e=self.new_exam();self.add(e)
        data='学号,姓名,班级\n001,张三,原班级\n009,张九,一班\n009,张九,一班\n'.encode('gb18030')
        code,res=self.t.upload('roster',e,'roster.csv',data)
        self.assertEqual(code,200);self.assertEqual(res['count'],1)
        self.assertEqual(self.t.state('?exam='+str(e))['count'],2)
    def test_export_excel_is_real_workbook(self):
        e=self.started();self.t.action('close',exam=e)
        code,content=self.t.download('records',e);self.assertEqual(code,200)
        from xml.etree import ElementTree as ET
        with zipfile.ZipFile(io.BytesIO(content)) as z:
            cells=ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
            values=[el.text for el in cells.iter() if el.tag.endswith('}t')]
            self.assertIn('001',values);self.assertIn('张三',values)
    def test_interrupted_archive_not_acknowledged(self):
        e=self.started();self.t.action('close',exam=e)
        env={'REQUEST_METHOD':'GET','PATH_INFO':'/api/download','QUERY_STRING':f'kind=archive&id={e}','REMOTE_ADDR':self.t.ip,'HTTP_COOKIE':self.t.cookie,'wsgi.url_scheme':'http'}
        stream=self.app(env,lambda *_:None);next(stream);stream.close()
        self.assertEqual(self.t.action('confirm_backup',exam=e)[0],409)
    def test_file_creation_failure_rolls_back_database(self):
        e=self.started();s=self.student()
        with patch.object(self.app.store,'save_blob',side_effect=OSError('disk full')):
            with self.assertLogs('exam',level='ERROR'):
                self.assertEqual(s.upload('submit',e,'answer.txt',b'a')[0],500)
        self.assertEqual(s.state()['files'],[])
    def test_invalid_config_is_atomic(self):
        before=self.admin.state()['config']
        result=self.admin.action('config',period=5,page_size=20,threshold=15,min_bytes=99,max_bytes=1,teacher_cleanup=True)
        self.assertEqual(result[0],400);self.assertEqual(self.admin.state()['config'],before)
    def test_manual_start_exact_threshold_and_outside(self):
        e=self.new_exam()
        with self.app.store.tx() as db:db.execute('UPDATE exams SET start=? WHERE id=?',(1000000,e))
        # 无登录过期干扰，固定为真实会话仍有效的未来时间。
        now=time.time()
        with self.app.store.tx() as db:db.execute('UPDATE exams SET start=? WHERE id=?',(now,e))
        with patch('core.time.time',return_value=now+900):self.assertEqual(self.t.action('start',exam=e)[0],200)
        self.t.action('close',exam=e);e2=self.new_exam()
        with self.app.store.tx() as db:db.execute('UPDATE exams SET start=? WHERE id=?',(now,e2))
        with patch('core.time.time',return_value=now+900.01):self.assertEqual(self.t.action('start',exam=e2)[0],409)
    def test_restart_recovers_uncommitted_cleanup_directory(self):
        e=self.started();s=self.student();s.upload('submit',e,'saved.txt',b'important')
        import os
        src=Path(self.tmp.name)/'uploads'/str(e)
        dst=Path(self.tmp.name)/f'.trash-{e}-crash'
        os.replace(src,dst)
        recovered=App(self.tmp.name);c=Client(recovered,s.ip);c.cookie=s.cookie
        files=c.state()['files'];self.assertEqual(c.download('file',files[0]['id'])[1],b'important')
        self.assertFalse(dst.exists())

    def test_teacher_cleanup_can_be_enabled(self):
        e=self.started();self.t.action('close',exam=e);self.t.download('archive',e);self.t.action('confirm_backup',exam=e)
        conf=dict(period=5,page_size=20,threshold=15,min_bytes=1,max_bytes=20971520,teacher_cleanup=True)
        self.admin.action('config',**conf)
        self.assertEqual(self.t.action('clean',exam=e)[0],200)

if __name__=='__main__':unittest.main(verbosity=2)
