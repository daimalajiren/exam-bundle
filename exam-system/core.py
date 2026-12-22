"""考试业务、事务与磁盘存储。外部输入必须经验证，不信任代理传入的 IP。"""
import contextlib
import csv
import hashlib
import hmac
import io
import ipaddress
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import logging
import sqlite3
import threading
import tempfile
from xml.sax.saxutils import escape
import time
import zipfile

BASE = Path(__file__).resolve().parent
DEFAULTS = dict(period=5, page_size=20, threshold=15, min_bytes=1,
                max_bytes=20*1024*1024, teacher_cleanup=False)

class BusinessError(Exception):
    def __init__(self, message, status=400):
        super().__init__(message)
        self.status = status

def require(condition, message, status=400):
    if not condition:
        raise BusinessError(message, status)

def text(value, label, maximum=120):
    require(isinstance(value, str) and 0 < len(value.strip()) <= maximum,
            f'{label}不能为空且长度不能超过{maximum}字符')
    require(not any(ord(c) < 32 for c in value), f'{label}包含控制字符')
    return value.strip()

def filename(value):
    value = text(value, '文件名', 160)
    require(value not in ('.', '..') and not re.search(r'[\\/:*?"<>|]', value)
            and not value.endswith(('.', ' ')), '文件名不合法，请去除路径及特殊字符')
    return value

def password_hash(password):
    salt = secrets.token_hex(16)
    return salt + ':' + hashlib.pbkdf2_hmac('sha256', password.encode(), bytes.fromhex(salt), 260000).hex()

def password_ok(password, encoded):
    salt, digest = encoded.split(':')
    return hmac.compare_digest(digest, hashlib.pbkdf2_hmac('sha256', password.encode(), bytes.fromhex(salt), 260000).hex())

def safe_csv(value):
    value = str(value or '')
    return "'"+value if value.lstrip().startswith(('=', '+', '-', '@')) else value

class Store:
    def __init__(self, root):
        self.root = Path(root).resolve()
        self.root.mkdir(parents=True, exist_ok=True)
        (self.root/'uploads').mkdir(exist_ok=True)
        self.lock = threading.RLock()
        self.db_path = self.root/'exam.sqlite3'
        with contextlib.closing(self.connect()) as db:
            db.execute('PRAGMA journal_mode=WAL')
            db.executescript((BASE/'schema.sql').read_text())
            for key, value in DEFAULTS.items():
                db.execute('INSERT OR IGNORE INTO config VALUES(?,?)', (key, json.dumps(value)))
            db.commit()
        with self.tx() as db:
            self.recover_trash(db)

    def connect(self):
        db = sqlite3.connect(self.db_path, timeout=60)
        db.row_factory = sqlite3.Row
        db.execute('PRAGMA foreign_keys=ON')
        return db

    @contextlib.contextmanager
    def tx(self):
        with self.lock:
            db = self.connect()
            try:
                db.execute('BEGIN IMMEDIATE')
                yield db
                db.commit()
            except BaseException:
                db.rollback()
                raise
            finally:
                db.close()

    def settings(self, db):
        return {r['key']:json.loads(r['value']) for r in db.execute('SELECT * FROM config')}

    def audit(self, db, actor, action, detail=''):
        db.execute('INSERT INTO audit(created,actor,action,detail) VALUES(?,?,?,?)',
                   (time.time(), str(actor), action, str(detail)))

    def recover_trash(self,db):
        for p in self.root.glob('.trash-*'):
            parts=p.name.split('-')
            if len(parts)!=3 or not parts[1].isdigit() or not p.is_dir(): continue
            eid=int(parts[1]); row=db.execute('SELECT state FROM exams WHERE id=?',(eid,)).fetchone()
            if not row or row['state']=='cleaned':
                shutil.rmtree(p,ignore_errors=True)
            else:
                src=self.root/'uploads'/str(eid)
                if not src.exists(): os.replace(p,src)
                else: logging.error('manual recovery required: %s',p)

    def tick(self):
        with self.tx() as db:
            self.recover_trash(db)
            db.execute('DELETE FROM sessions WHERE expires<?', (time.time(),))
            db.execute('DELETE FROM failures WHERE created<?', (time.time()-600,))
            if not db.execute("SELECT 1 FROM exams WHERE state='running'").fetchone():
                exam = db.execute("SELECT * FROM exams WHERE state='draft' AND auto=1 AND start<=? ORDER BY start,id LIMIT 1", (time.time(),)).fetchone()
                if exam:
                    db.execute("UPDATE exams SET state='running' WHERE id=?", (exam['id'],))
                    self.audit(db, 'scheduler', 'auto_start', exam['id'])

    def actor(self, db, token, ip):
        sess = db.execute('SELECT * FROM sessions WHERE token=? AND expires>?',
                          (hashlib.sha256(token.encode()).hexdigest(), time.time())).fetchone() if token else None
        if not sess:
            return None
        if sess['role'] == 'bootstrap':
            if db.execute('SELECT 1 FROM users WHERE is_admin=1').fetchone():
                return None
            user = dict(id=0, username='admin', name='默认管理员', is_admin=1, role='bootstrap')
        elif sess['role'] == 'student':
            s = db.execute('SELECT s.*,e.state,e.name exam_name FROM students s JOIN exams e ON e.id=s.exam WHERE s.id=?', (sess['actor'],)).fetchone()
            if not s or s['state']!='running' or s['ip']!=ip or s['epoch']!=sess['epoch']:
                return None
            user = dict(s); user['role']='student'
        else:
            u = db.execute('SELECT id,username,name,is_admin FROM users WHERE id=?', (sess['actor'],)).fetchone()
            if not u:
                return None
            user = dict(u); user['role']='teacher'
        user['csrf'] = sess['csrf']
        return user

    def login(self, data, ip, old_token=''):
        ip = str(ipaddress.ip_address(ip))
        error = None
        with self.tx() as db:
            require(db.execute('SELECT COUNT(*) FROM failures WHERE ip=? AND created>?',
                    (ip,time.time()-600)).fetchone()[0] < 15, '登录失败过多，请稍后再试', 429)
            try:
                role = data.get('role')
                require(role in ('student','teacher','admin'), '请选择登录身份')
                epoch=0
                if role == 'student':
                    e = db.execute("SELECT * FROM exams WHERE state='running'").fetchone()
                    require(e, '当前没有已开启的考试', 403)
                    s = db.execute('SELECT * FROM students WHERE exam=? AND number=? AND name=?',
                                   (e['id'],data.get('username',''),data.get('password',''))).fetchone()
                    require(s, '学号或姓名错误', 401)
                    require(not s['ip'] or s['ip']==ip, '该学生已绑定其他 IP，请联系监考教师解锁', 403)
                    other=db.execute('SELECT id FROM students WHERE exam=? AND ip=?', (e['id'],ip)).fetchone()
                    require(not other or other['id']==s['id'], '本机 IP 已绑定其他学生，请联系监考教师',403)
                    db.execute('UPDATE students SET ip=?,login_at=COALESCE(login_at,?) WHERE id=?', (ip,time.time(),s['id']))
                    actor=s['id']; epoch=s['epoch']
                else:
                    u = db.execute('SELECT * FROM users WHERE username=?', (data.get('username',''),)).fetchone()
                    bootstrap = role=='admin' and not db.execute('SELECT 1 FROM users WHERE is_admin=1').fetchone()
                    if bootstrap and data.get('username')=='admin' and data.get('password')=='admin':
                        role='bootstrap'; actor=0
                    else:
                        require(u and password_ok(data.get('password',''),u['password']), '用户名或密码错误',401)
                        require(role!='admin' or u['is_admin'], '此帐号没有管理员权限',403)
                        actor=u['id']; role='teacher'
                token=secrets.token_urlsafe(32); csrf=secrets.token_urlsafe(24)
                if old_token:
                    db.execute('DELETE FROM sessions WHERE token=?', (hashlib.sha256(old_token.encode()).hexdigest(),))
                db.execute('INSERT INTO sessions VALUES(?,?,?,?,?,?)',
                           (hashlib.sha256(token.encode()).hexdigest(),csrf,role,actor,epoch,time.time()+43200))
                self.audit(db, f'{role}:{actor}', 'login', ip)
            except BusinessError as exc:
                db.execute('INSERT INTO failures VALUES(?,?)', (ip,time.time()))
                error=exc
        if error:
            raise error
        return token

    def exam(self, db, eid):
        row=db.execute('SELECT e.*,u.name owner_name FROM exams e JOIN users u ON u.id=e.owner WHERE e.id=?',(eid,)).fetchone()
        require(row, '考试不存在',404)
        return row

    def staff(self, actor):
        require(actor and actor['role']!='student', '请以教师或管理员身份登录',403)

    def owner(self, actor, e):
        self.staff(actor)
        require(actor['role']!='bootstrap' and e['owner']==actor['id'], '仅主考教师可执行该操作',403)

    def monitor(self, actor, e):
        self.staff(actor)
        require(actor['role']!='bootstrap', '请使用教师帐号监考',403)
        require(e['state']=='running', '仅考试进行中可执行监考操作',409)

    def save_blob(self, content, folder):
        path='uploads/'+folder+'/'+secrets.token_hex(24)
        target=self.root/path
        target.parent.mkdir(parents=True,exist_ok=True)
        with target.open('xb') as f:
            f.write(content); f.flush(); os.fsync(f.fileno())
        return path

    def unlink(self, path):
        if path:
            (self.root/path).unlink(missing_ok=True)

    def parse_roster(self, name, content):
        try:
            if name.lower().endswith('.csv'):
                try: src=content.decode('utf-8-sig')
                except UnicodeDecodeError: src=content.decode('gb18030')
                rows=list(csv.reader(io.StringIO(src)))
            elif name.lower().endswith('.xls'):
                import xlrd
                book=xlrd.open_workbook(file_contents=content)
                sheet=book.sheet_by_index(0)
                rows=[]
                for i in range(sheet.nrows):
                    rows.append([str(int(c.value)) if c.ctype==2 and float(c.value).is_integer() else str(c.value) for c in sheet.row(i)])
            else:
                raise BusinessError('名单只接受 .csv 或 Excel 2003 .xls')
            require(rows and rows[0]==['学号','姓名','班级'], '首行必须严格为：学号,姓名,班级')
            out=[]; seen=set()
            for i,row in enumerate(rows[1:],2):
                if not any(row): continue
                require(len(row)==3, f'第{i}行必须为三列')
                n,who,cls=(text(row[0],'学号',40),text(row[1],'姓名',60),text(row[2],'班级',100))
                if n in seen: continue
                seen.add(n); out.append((n,who,cls))
            require(0 < len(out) <= 10000,'名单须包含有效学生，且不能超过10000人')
            return out
        except BusinessError:
            raise
        except ImportError:
            raise BusinessError('读取 XLS 需要安装 requirements.txt 中的 xlrd；也可直接使用 CSV')
        except Exception:
            raise BusinessError('无法解析名单，请检查编码和文件格式')

    def action(self, actor, data, upload, token, ip):
        """所有写操作在同一事务中重新鉴权，避免考试结束/解锁的竞争。"""
        old_paths=[]; new_paths=[]; moved=None
        try:
            with self.tx() as db:
                actor=self.actor(db,token,ip)
                require(actor, '登录已过期，请重新登录',401)
                require(hmac.compare_digest(actor['csrf'],str(data.get('csrf',''))), '请求校验失败，请刷新页面',403)
                op=data.get('op'); result={}
                if op=='logout':
                    db.execute('DELETE FROM sessions WHERE token=?',(hashlib.sha256(token.encode()).hexdigest(),))
                elif op=='password':
                    require(actor['role']=='teacher','默认管理员及学生不能修改口令',403)
                    u=db.execute('SELECT * FROM users WHERE id=?',(actor['id'],)).fetchone()
                    require(password_ok(data.get('old',''),u['password']),'原密码不正确')
                    new=text(data.get('new',''),'新密码',128)
                    require(len(new)>=8,'新密码至少8字符')
                    db.execute('UPDATE users SET password=? WHERE id=?',(password_hash(new),actor['id']))
                    db.execute("DELETE FROM sessions WHERE actor=? AND role='teacher'",(actor['id'],))
                elif op in ('user_save','user_delete'):
                    require(actor.get('is_admin'), '仅管理员可管理教师',403)
                    uid=int(data.get('id') or 0)
                    if op=='user_delete':
                        require(uid!=actor['id'],'不能删除当前帐号')
                        require(not db.execute('SELECT 1 FROM exams WHERE owner=?',(uid,)).fetchone(),'请先处理该教师创建的考试')
                        db.execute('DELETE FROM users WHERE id=?',(uid,))
                    else:
                        uname=text(data.get('username',''),'用户名',40)
                        name=text(data.get('name',''),'姓名',60)
                        admin=1 if data.get('is_admin') is True else 0
                        passwd=data.get('password','')
                        require(not passwd or 8<=len(passwd)<=128,'教师密码须为8至128字符')
                        if uid:
                            require(db.execute('SELECT 1 FROM users WHERE id=?',(uid,)).fetchone(),'教师不存在',404)
                            db.execute('UPDATE users SET username=?,name=?,is_admin=? WHERE id=?',(uname,name,admin,uid))
                            if passwd: db.execute('UPDATE users SET password=? WHERE id=?',(password_hash(passwd),uid))
                        else:
                            require(passwd,'新建教师必须设置密码')
                            cur=db.execute('INSERT INTO users(username,name,password,is_admin) VALUES(?,?,?,?)',(uname,name,password_hash(passwd),admin)); uid=cur.lastrowid
                        result['id']=uid
                    db.execute("DELETE FROM sessions WHERE actor=? AND role='teacher'",(uid,))
                elif op=='config':
                    require(actor.get('is_admin'),'仅管理员可配置系统',403)
                    limits={'period':(1,60),'page_size':(5,100),'threshold':(0,1440),'min_bytes':(0,100*1024*1024),'max_bytes':(1,100*1024*1024)}
                    conf={k:int(data[k]) for k in limits}
                    require(all(a<=conf[k]<=b for k,(a,b) in limits.items()),'配置超出允许范围')
                    require(conf['min_bytes']<=conf['max_bytes'],'文件下限不能大于上限')
                    conf['teacher_cleanup']=data.get('teacher_cleanup') is True
                    for k,v in conf.items(): db.execute('UPDATE config SET value=? WHERE key=?',(json.dumps(v),k))
                elif op=='exam_create':
                    self.staff(actor); require(actor['role']!='bootstrap','请先创建教师，再使用教师帐号创建考试',403)
                    name=text(data.get('name',''),'考试名称')
                    start=float(data['start']); require(0<start<32503680000,'开始时间无效')
                    cur=db.execute('INSERT INTO exams(name,owner,start,auto) VALUES(?,?,?,?)',(name,actor['id'],start,int(data.get('auto') is True)))
                    result['id']=cur.lastrowid
                else:
                    e=self.exam(db,int(data['exam']))
                    if op=='exam_edit':
                        self.owner(actor,e); require(e['state']=='draft','考试开始后不能编辑',409)
                        name=text(data.get('name',''),'考试名称'); start=float(data['start'])
                        require(0<start<32503680000,'开始时间无效')
                        db.execute('UPDATE exams SET name=?,start=?,auto=? WHERE id=?',(name,start,int(data.get('auto') is True),e['id']))
                    elif op=='paper':
                        self.owner(actor,e); require(e['state']=='draft','只能考前上传试卷',409)
                        require(upload,'请选择试卷文件'); n,content=upload
                        require(0<len(content)<=100*1024*1024,'试卷文件须在有效大小范围内')
                        path=self.save_blob(content,f"{e['id']}/papers"); new_paths.append(path); old_paths.append(e['paper_path'])
                        db.execute('UPDATE exams SET paper_name=?,paper_path=? WHERE id=?',(filename(n),path,e['id']))
                    elif op in ('student_save','student_delete','roster'):
                        if e['state']=='draft': self.owner(actor,e)
                        else: self.monitor(actor,e)
                        if op=='roster':
                            require(e['state']=='draft','仅考前可批量导入',409)
                            require(upload and len(upload[1])<=8*1024*1024,'名单文件不能大于8MiB')
                            rows=self.parse_roster(*upload)
                            existing={r[0] for r in db.execute('SELECT number FROM students WHERE exam=?',(e['id'],))}
                            before=len(rows); rows=[r for r in rows if r[0] not in existing]
                            result['skipped']=before-len(rows)
                            db.executemany('INSERT INTO students(exam,number,name,class_name) VALUES(?,?,?,?)',[(e['id'],*r) for r in rows]); result['count']=len(rows)
                        elif op=='student_delete':
                            require(e['state']=='draft','只允许在考前删除学生',409)
                            db.execute('DELETE FROM students WHERE id=? AND exam=?',(int(data['id']),e['id']))
                        else:
                            sid=int(data.get('id') or 0)
                            n=text(data.get('number',''),'学号',40); who=text(data.get('name',''),'姓名',60); cls=text(data.get('class_name',''),'班级',100)
                            if sid:
                                require(e['state']=='draft','考试中仅允许添加新学生',409)
                                require(db.execute('SELECT 1 FROM students WHERE id=? AND exam=?',(sid,e['id'])).fetchone(),'学生不存在',404)
                                db.execute('UPDATE students SET number=?,name=?,class_name=? WHERE id=?',(n,who,cls,sid))
                            else: db.execute('INSERT INTO students(exam,number,name,class_name) VALUES(?,?,?,?)',(e['id'],n,who,cls))
                    elif op=='start':
                        self.owner(actor,e); require(e['state']=='draft','考试状态不允许开启',409)
                        require(abs(time.time()-e['start'])<=self.settings(db)['threshold']*60,'超出手动开启时间阈值',409)
                        require(not db.execute("SELECT 1 FROM exams WHERE state='running'").fetchone(),'已有一场考试正在进行',409)
                        db.execute("UPDATE exams SET state='running' WHERE id=?",(e['id'],))
                    elif op=='close':
                        self.owner(actor,e); require(e['state']=='running','考试未在进行中',409)
                        db.execute("UPDATE exams SET state='closed' WHERE id=?",(e['id'],))
                    elif op=='unlock':
                        self.monitor(actor,e)
                        db.execute('UPDATE students SET ip=NULL,epoch=epoch+1 WHERE id=? AND exam=?',(int(data['id']),e['id']))
                    elif op in ('notice_add','notice_delete'):
                        self.monitor(actor,e)
                        if op=='notice_add': db.execute('INSERT INTO notices(exam,author,body,created) VALUES(?,?,?,?)',(e['id'],actor['name'],text(data.get('body',''),'通知',2000),time.time()))
                        else: db.execute('DELETE FROM notices WHERE id=? AND exam=?',(int(data['id']),e['id']))
                    elif op=='submit':
                        require(actor['role']=='student' and actor['exam']==e['id'] and e['state']=='running','当前无法提交答案',403)
                        require(upload,'请选择答案文件'); n,content=upload; n=filename(n)
                        conf=self.settings(db); require(conf['min_bytes']<=len(content)<=conf['max_bytes'],'文件大小超出系统允许范围')
                        existing=db.execute('SELECT path,size FROM files WHERE student=? AND name=?',(actor['id'],n)).fetchone()
                        quota=db.execute('SELECT COALESCE(SUM(size),0),COUNT(*) FROM files WHERE student=?',(actor['id'],)).fetchone()
                        require(quota[0]-(existing['size'] if existing else 0)+len(content)<=500*1024*1024 and (existing or quota[1]<100),'个人文件配额已满，请联系监考教师')
                        path=self.save_blob(content,f"{e['id']}/answers/{actor['id']}"); new_paths.append(path)
                        if existing: old_paths.append(existing['path'])
                        now=time.time(); digest=hashlib.sha256(content).hexdigest()
                        db.execute('INSERT INTO files(student,name,path,size,sha256,updated) VALUES(?,?,?,?,?,?) ON CONFLICT(student,name) DO UPDATE SET path=excluded.path,size=excluded.size,sha256=excluded.sha256,updated=excluded.updated', (actor['id'],n,path,len(content),digest,now))
                        db.execute('UPDATE students SET last_submit=? WHERE id=?',(now,actor['id']))
                        result['sha256']=digest
                    elif op=='confirm_backup':
                        self.owner(actor,e); require(e['state']=='closed' and e['downloaded'],'请先在考试结束后完整下载答卷',409)
                        db.execute('UPDATE exams SET backed_up=1 WHERE id=?',(e['id'],))
                    elif op in ('clean','exam_delete'):
                        self.staff(actor)
                        require(actor.get('is_admin') or (e['owner']==actor['id'] and self.settings(db)['teacher_cleanup']),'没有清理权限',403)
                        if op=='clean':
                            require(e['state']=='closed' and e['backed_up'],'仅结束并确认备份的考试可清理',409)
                            old_paths += [r[0] for r in db.execute('SELECT f.path FROM files f JOIN students s ON s.id=f.student WHERE s.exam=?',(e['id'],))]
                            old_paths.append(e['paper_path'])
                            db.execute('DELETE FROM sessions WHERE role=? AND actor IN (SELECT id FROM students WHERE exam=?)',('student',e['id']))
                            db.execute('DELETE FROM students WHERE exam=?',(e['id'],)); db.execute('DELETE FROM notices WHERE exam=?',(e['id'],))
                            db.execute("UPDATE exams SET state='cleaned',paper_name=NULL,paper_path=NULL WHERE id=?",(e['id'],))
                            src=self.root/'uploads'/str(e['id'])
                            if src.exists():
                                dst=self.root/('.trash-'+str(e['id'])+'-'+secrets.token_hex(12))
                                os.replace(src,dst); moved=(src,dst)
                        else:
                            require(e['state']=='cleaned','只能删除已清理的考试',409)
                            db.execute('DELETE FROM exams WHERE id=?',(e['id'],))
                    else: raise BusinessError('未知操作',404)
                self.audit(db, f"{actor['role']}:{actor['id']}",op,data.get('exam',''))
            for p in old_paths:
                try: self.unlink(p)
                except OSError: logging.exception('old file deletion failed: %s',p)
            if moved: shutil.rmtree(moved[1],ignore_errors=True)
            return result
        except BaseException:
            if moved: os.replace(moved[1],moved[0])
            for p in new_paths: self.unlink(p)
            raise

    def dashboard(self, token, ip, query):
        with self.tx() as db:
            actor=self.actor(db,token,ip)
            active=db.execute("SELECT id,name FROM exams WHERE state='running'").fetchone()
            result=dict(user=actor,active=dict(active) if active else None,config=self.settings(db),server_time=time.time())
            if not actor: return result
            if actor['role']=='student':
                result['exam']=dict(self.exam(db,actor['exam']))
                result['files']=[dict(r) for r in db.execute('SELECT id,name,size,sha256,updated FROM files WHERE student=? ORDER BY updated DESC',(actor['id'],))]
                result['notices']=[dict(r) for r in db.execute('SELECT * FROM notices WHERE exam=? ORDER BY id DESC',(actor['exam'],))]
            else:
                result['exams']=[dict(r) for r in db.execute('SELECT e.*,u.name owner_name,(SELECT COUNT(*) FROM students s WHERE s.exam=e.id) total,(SELECT COUNT(*) FROM students s WHERE s.exam=e.id AND s.login_at IS NOT NULL) logged,(SELECT COUNT(*) FROM students s WHERE s.exam=e.id AND s.last_submit IS NOT NULL) submitted FROM exams e JOIN users u ON u.id=e.owner ORDER BY e.id DESC')]
                if actor.get('is_admin'):
                    result['users']=[dict(r) for r in db.execute('SELECT id,username,name,is_admin FROM users ORDER BY id')]
                    result['audit']=[dict(r) for r in db.execute('SELECT * FROM audit ORDER BY id DESC LIMIT 100')]
                eid=query.get('exam')
                if eid:
                    e=self.exam(db,int(eid)); result['exam']=dict(e)
                    # 主考教师可查看自己的历史名单；其他教师只监考进行中的考试。
                    require(e['owner']==actor['id'] or (e['state']=='running' and actor['role']!='bootstrap') or actor.get('is_admin'),'没有查看名单权限',403)
                    kw=query.get('q','')[:100]; filt=query.get('filter','all')
                    clauses=['exam=?']; args=[e['id']]
                    if kw: clauses.append('(instr(number,?) OR instr(name,?) OR instr(COALESCE(ip,\'\'),?) OR instr(class_name,?))'); args.extend([kw]*4)
                    filters={'logged':'login_at IS NOT NULL','absent':'login_at IS NULL','submitted':'last_submit IS NOT NULL','missing':'last_submit IS NULL','logged_missing':'login_at IS NOT NULL AND last_submit IS NULL'}
                    if filt in filters: clauses.append(filters[filt])
                    where=' AND '.join(clauses)
                    count=db.execute('SELECT COUNT(*) FROM students WHERE '+where,args).fetchone()[0]
                    size=result['config']['page_size']; page=max(1,int(query.get('page','1'))); pages=max(1,(count+size-1)//size); page=min(page,pages)
                    result.update(count=count,page=page,pages=pages,students=[dict(r) for r in db.execute('SELECT * FROM students WHERE '+where+' ORDER BY number LIMIT ? OFFSET ?',args+[size,(page-1)*size])])
                    result['notices']=[dict(r) for r in db.execute('SELECT * FROM notices WHERE exam=? ORDER BY id DESC',(e['id'],))]
            # 不向前端暴露服务器磁盘路径。
            for e in result.get('exams',[])+([result['exam']] if result.get('exam') else []): e.pop('paper_path',None)
            return result

    def download(self, token, ip, kind, ident):
        with self.tx() as db:
            actor=self.actor(db,token,ip); require(actor,'请重新登录',401)
            if kind=='file':
                f=db.execute('SELECT * FROM files WHERE id=?',(ident,)).fetchone()
                require(f and actor['role']=='student' and f['student']==actor['id'],'无权访问此文件',403)
                return f['name'], (self.root/f['path']).read_bytes(), 'application/octet-stream'
            e=self.exam(db,ident)
            if kind=='paper':
                if actor['role']=='student': require(actor['exam']==e['id'],'无权访问该试卷',403)
                else: require(e['owner']==actor['id'] or (actor['role']!='bootstrap' and e['state']=='running'),'无权访问该试卷',403)
                require(e['paper_path'],'尚未上传试卷',404)
                return e['paper_name'],(self.root/e['paper_path']).read_bytes(),'application/octet-stream'
            self.owner(actor,e)
            require(e['state']=='closed','考试结束后才可以导出',409)
            rows=db.execute('SELECT * FROM students WHERE exam=? ORDER BY number',(e['id'],)).fetchall()
            csvout=io.StringIO(); writer=csv.writer(csvout); writer.writerow(['班级','学号','姓名','最后提交时间'])
            for s in rows:
                writer.writerow([safe_csv(s['class_name']),safe_csv(s['number']),safe_csv(s['name']),time.strftime('%Y-%m-%d %H:%M:%S',time.localtime(s['last_submit'])) if s['last_submit'] else '未提交'])
            if kind=='records':
                return '提交记录.xlsx', make_xlsx(list(csv.reader(io.StringIO(csvout.getvalue())))), 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
            require(kind=='archive','下载类型无效',404)
            buf=tempfile.SpooledTemporaryFile(max_size=8*1024*1024); manifest=[]
            with zipfile.ZipFile(buf,'w',zipfile.ZIP_DEFLATED) as z:
                z.writestr('提交记录.csv',csvout.getvalue().encode('utf-8-sig'))
                z.writestr('提交记录.xlsx',make_xlsx(list(csv.reader(io.StringIO(csvout.getvalue())))))
                for s in rows:
                    folder=re.sub(r'[^\w\-\u4e00-\u9fff]','_',s['number']+'_'+s['name'])+f"_{s['id']}/"
                    z.writestr(folder,b'')
                    for f in db.execute('SELECT * FROM files WHERE student=?',(s['id'],)):
                        content=(self.root/f['path']).read_bytes()
                        require(hashlib.sha256(content).hexdigest()==f['sha256'],'答卷文件校验失败，请联系管理员',500)
                        z.writestr(folder+f['name'],content)
                        manifest.append(dict(path=folder+f['name'],size=f['size'],sha256=f['sha256']))
                z.writestr('校验清单.json',json.dumps(manifest,ensure_ascii=False,indent=2))
            buf.seek(0)
            return '答卷归档.zip',buf,'application/zip'

    def delivered(self, eid):
        with self.tx() as db:
            db.execute("UPDATE exams SET downloaded=1 WHERE id=? AND state='closed'",(eid,))
            self.audit(db,'server','archive_transmitted',eid)


def make_xlsx(rows):
    """所有单元格均使用 inlineStr，避免把学号变数字或执行公式。"""
    buf=io.BytesIO()
    ns='http://schemas.openxmlformats.org/spreadsheetml/2006/main'
    sheet='<worksheet xmlns="'+ns+'"><sheetData>'
    for i,row in enumerate(rows,1):
        sheet+=f'<row r="{i}">'
        for j,v in enumerate(row):
            cell=chr(65+j)+str(i)
            sheet+=f'<c r="{cell}" t="inlineStr"><is><t xml:space="preserve">{escape(str(v))}</t></is></c>'
        sheet+='</row>'
    sheet+='</sheetData></worksheet>'
    with zipfile.ZipFile(buf,'w',zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml','<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>')
        z.writestr('_rels/.rels','<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>')
        z.writestr('xl/workbook.xml','<workbook xmlns="'+ns+'" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="提交记录" sheetId="1" r:id="rId1"/></sheets></workbook>')
        z.writestr('xl/_rels/workbook.xml.rels','<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>')
        z.writestr('xl/worksheets/sheet1.xml',sheet)
    return buf.getvalue()
