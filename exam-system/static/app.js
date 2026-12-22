'use strict';
const $=s=>document.querySelector(s);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const date=t=>t?new Date(t*1000).toLocaleString('zh-CN',{hour12:false}):'—';
const sizes=n=>n>=1048576?(n/1048576).toFixed(2)+' MiB':n>=1024?(n/1024).toFixed(1)+' KiB':n+' B';
const stateNames={draft:'未开始',running:'进行中',closed:'已结束',cleaned:'已清理'};
const badge=e=>`<span class="badge ${esc(e.state)}">${esc(stateNames[e.state])}</span>`;
const btn=(label,action,id='',cls='subtle small')=>`<button class="${cls}" data-act="${action}" data-id="${esc(id)}">${label}</button>`;
const input=(name,label,value='',type='text',required=true)=>`<label for="field-${name}">${label}</label><input id="field-${name}" name="${name}" type="${type}" value="${esc(value)}" ${required?'required':''}>`;
const check=(name,label,value=false)=>`<label><input name="${name}" type="checkbox" ${value?'checked':''}>${label}</label>`;
const empty=(n,message='暂无记录')=>`<tr><td colspan="${n}" class="empty">${message}</td></tr>`;
const download=(kind,id,label)=>`<a class="button subtle small" href="/api/download?kind=${kind}&id=${id}">${label}</a>`;
let S=null, view='exams', eid=null, query={q:'',filter:'all',page:1}, loginRole='student', timer, toastTimer;
function toast(message,error=false){clearTimeout(toastTimer);const el=$('#toast');el.textContent=message;el.classList.toggle('error',error);el.style.display='block';toastTimer=setTimeout(()=>el.style.display='none',6000)}
async function api(url, options={}){const r=await fetch(url,options);let d;try{d=await r.json()}catch{throw Error('服务器响应异常')}if(!r.ok)throw Error(d.error||'操作失败');return d}
function params(){return new URLSearchParams(eid?{exam:eid,...query}:{}).toString()}
async function sync(render=true){
 try{
  const old=S;S=await api('/api/state?'+params());
  if(render||!old||old.user?.role!==S.user?.role){renderAll()}else{
   if(!S.user||S.user.role==='student'){
    if(S.user){$('#notices').innerHTML=notices();$('#last-sync').textContent='通知已同步 · '+new Date().toLocaleTimeString()}
    else if(old.active?.id!==S.active?.id)renderAll();
   }else{
    const e=S.exams.find(x=>x.id===Number(eid));
    if(e){if(old.exam?.state!==S.exam?.state){renderAll()}document.querySelectorAll('[data-stat]').forEach(el=>el.textContent=el.dataset.stat==='missing'?e.total-e.submitted:e[el.dataset.stat]);const no=$('#notices');if(no)no.innerHTML=notices();const be=$('#backup-button');if(be)be.disabled=!e.downloaded}
   }
  }
  const warn=$('#network');if(warn)warn.textContent='';
 }catch(e){if(render)toast(e.message,true);else{const el=$('#network');if(el)el.textContent='连接中断，正在重试'}}
 clearTimeout(timer);timer=setTimeout(()=>sync(false),Math.max(1,S?.config.period||5)*1000);
}
function renderAll(){
 const u=S.user;
 $('#identity').innerHTML=u?`<span>${esc(u.name)} · ${u.role==='student'?'考生':u.is_admin?'管理员':'教师'}</span>${u.role==='teacher'?btn('修改密码','password'):''}${btn('退出','logout')}`:'<span class="muted">校园考务工作台</span>';
 $('#sidebar').hidden=!u;
 if(!u){$('.layout').style.gridTemplateColumns='1fr';renderLogin();return}
 $('.layout').style.gridTemplateColumns='';
 const links=u.role==='student'?[['student','我的考试']]:[['exams','考试工作台'],...(u.is_admin?[['users','教师与管理员'],['config','系统配置'],['audit','操作日志']]:[])];
 if(u.role==='student')view='student';
 $('#sidebar').innerHTML=`<div class="label">工作空间</div><nav>${links.map(([k,n])=>btn(n,'nav',k,k===view?'active':'')).join('')}</nav>`;
 if(view==='student')renderStudent();else if(view==='users')renderUsers();else if(view==='config')renderConfig();else if(view==='audit')renderAudit();else if(eid&&S.exam)renderExam();else renderExams();
}
function renderLogin(){
 const student=loginRole==='student';
 $('#app').innerHTML=`<div class="login-shell"><section class="login-intro"><div class="eyebrow">EXAMINATION / 工作台</div><h1>让每一份答卷，<br>都有迹可循。</h1><p class="muted">从考前准备到考后归档，把考场秩序交给系统，让师生专注于考试本身。</p><div class="line"></div><div class="step"><b>01</b><span>教师创建考试，准备试卷与考生名单</span></div><div class="step"><b>02</b><span>考生绑定考试电脑，下载与提交答卷</span></div><div class="step"><b>03</b><span>主考教师结束考试，下载并确认归档</span></div></section><section class="panel login-card"><div class="tabs">${[['student','学生'],['teacher','教师'],['admin','管理员']].map(([k,n])=>btn(n,'role',k,k===loginRole?'active':'')).join('')}</div><h2>${student?'进入我的考试':'登录考务工作台'}</h2><div class="callout">${S.active?`正在进行：${esc(S.active.name)}`:'当前没有已开启的考试'}<div class="muted">${student?'请使用名单中的学号和姓名登录':'请输入管理员分配的帐号'}</div></div><form id="login">${input('username',student?'学号':'用户名')}${input('password',student?'姓名':'密码','',student?'text':'password')}<button class="submit" type="submit">${student?'进入考试':'登录'}</button></form><p class="muted"><small>${student?'一名学生绑定一个 IP；更换电脑请联系监考教师解锁。':'首次使用：管理员 admin / admin。创建管理员教师后，默认帐号自动失效。'}</small></p><span id="network"></span></section></div>`;
}
function renderExams(){
 const exams=S.exams, running=exams.filter(e=>e.state==='running');
 $('#app').innerHTML=`<div class="eyebrow">OVERVIEW / 考试管理</div><div class="heading"><div><h1>考试工作台</h1><span class="muted">管理准备进度，掌握考场动态，完成答卷归档。</span></div><div class="row">${btn('刷新','refresh')}${S.user.role!=='bootstrap'?btn('＋ 新建考试','new-exam','',''):''}</div></div><div class="stats"><div class="stat"><span>全部考试</span><strong>${exams.length}</strong></div><div class="stat"><span>正在进行</span><strong>${running.length}</strong></div><div class="stat"><span>待开始</span><strong>${exams.filter(e=>e.state==='draft').length}</strong></div><div class="stat"><span>已结束 / 已清理</span><strong>${exams.filter(e=>['closed','cleaned'].includes(e.state)).length}</strong></div></div>${S.user.role==='bootstrap'?'<div class="callout">先在“教师与管理员”中创建教师帐号。勾选管理员权限后，默认管理员会话会自动失效，请使用新帐号登录。</div>':''}<section class="panel"><div class="heading"><h2>考试列表</h2><span class="muted">同一时间仅允许开启一场考试</span></div><div class="table-wrap"><table><thead><tr><th>考试名称</th><th>主考教师</th><th>计划开始</th><th>状态</th><th>提交 / 应考</th><th>操作</th></tr></thead><tbody>${exams.map(e=>`<tr><td class="title">${esc(e.name)}<div class="muted"><small>${e.auto?'自动开启':'手动开启'} · #${e.id}</small></div></td><td>${esc(e.owner_name)}</td><td>${date(e.start)}</td><td>${badge(e)}</td><td>${e.submitted} / ${e.total}</td><td>${btn('进入管理 →','exam',e.id)}</td></tr>`).join('')||empty(6,'尚无考试。请先创建教师帐号，再新建考试。')}</tbody></table></div></section><p class="muted" id="network"></p>`;
}
function stats(e){return `<div class="stats">${[['total','应考人数','all'],['logged','已登录','logged'],['submitted','已提交','submitted'],['missing','未提交','missing']].map(([k,label,f])=>`<button class="stat" data-act="filter" data-id="${f}"><span>${label}</span><strong data-stat="${k}">${k==='missing'?e.total-e.submitted:e[k]}</strong></button>`).join('')}</div>`}
function notices(){return S.notices?.map(n=>`<div class="notice">${esc(n.body)}<small>${esc(n.author)} · ${date(n.created)} ${S.user.role!=='student'&&S.exam?.state==='running'?btn('删除','notice-delete',n.id):''}</small></div>`).join('')||'<p class="muted">暂无考试通知</p>'}
function renderExam(){
 const e=S.exam, full=S.exams.find(x=>x.id===e.id), own=e.owner===S.user.id&&S.user.role!=='bootstrap', draft=e.state==='draft', running=e.state==='running', closed=e.state==='closed', canClean=S.user.is_admin||(own&&S.config.teacher_cleanup), monitor=running&&S.user.role!=='bootstrap';
 const actions=[btn('返回列表','back'),btn('刷新数据','refresh')];
 if(own&&draft)actions.push(btn('编辑考试','edit-exam'),btn('开启考试','start','',''));
 if(own&&running)actions.push(btn('结束考试','close','','danger'));
 if(closed&&own)actions.push(download('archive',e.id,'下载全部答卷 ZIP'),download('records',e.id,'导出提交记录 Excel'),`<button id="backup-button" class="subtle small" data-act="confirm-backup" ${!e.downloaded?'disabled':''}>${e.backed_up?'已确认备份':'确认已保存备份'}</button>`);
 if(canClean&&closed)actions.push(btn('清理考试','clean','','danger small'));
 if(canClean&&e.state==='cleaned')actions.push(btn('删除考试','exam-delete','','danger small'));
 $('#app').innerHTML=`<div class="eyebrow">EXAM / #${e.id}</div><div class="heading"><div><h1>${esc(e.name)}</h1><div class="row muted">${badge(e)}<span>主考：${esc(e.owner_name)} · ${date(e.start)}</span></div></div></div><div class="row actions">${actions.join('')}</div>${stats(full)}${closed?'<div class="callout">考试已结束，学生及监考操作已停用。主考教师下载答卷后，请检查 ZIP 与校验清单，确认备份，再由有权限的用户清理。</div>':''}${draft&&own?`<div class="split"><section class="panel"><h2>考试试卷</h2><p class="muted">可上传任意格式试卷；重复上传以最后一次为准。</p>${e.paper_name?download('paper',e.id,esc(e.paper_name)):'<p>尚未上传</p>'}<form data-op="paper"><label for="paper-file">选择试卷</label><input id="paper-file" name="file" type="file" required><button class="submit" type="submit">上传试卷</button></form></section><section class="panel"><h2>批量导入名单</h2><p class="muted">Excel 2003 .xls 或 CSV，首行：学号、姓名、班级。学号请设为文本，保留前导零。</p><button class="subtle small" data-act="template">下载 CSV 模板</button><form data-op="roster"><label for="roster-file">选择名单</label><input id="roster-file" name="file" type="file" accept=".csv,.xls" required><button class="submit" type="submit">校验并导入</button></form></section></div>`:''}<section class="panel"><div class="heading"><h2>考生名单与提交情况</h2>${(draft&&own)||monitor?btn('＋ 添加考生','student-new'):''}</div><form id="search" class="row search"><input name="q" aria-label="搜索考生" placeholder="学号 / 姓名 / 班级 / IP" value="${esc(query.q)}"><select name="filter" aria-label="筛选状态">${[['all','全部考生'],['logged','已登录'],['absent','未登录'],['submitted','已提交'],['missing','未提交'],['logged_missing','已登录但未提交']].map(([k,n])=>`<option value="${k}" ${query.filter===k?'selected':''}>${n}</option>`).join('')}</select><button type="submit">查询</button></form><div class="table-wrap"><table><thead><tr><th>学号</th><th>姓名 / 班级</th><th>绑定 IP</th><th>首次登录</th><th>最后提交</th><th>操作</th></tr></thead><tbody>${S.students.map(s=>`<tr><td class="mono">${esc(s.number)}</td><td>${esc(s.name)}<div class="muted"><small>${esc(s.class_name)}</small></div></td><td class="mono">${esc(s.ip||'未绑定')}</td><td>${date(s.login_at)}</td><td>${s.last_submit?`<span class="badge running">已提交</span> ${date(s.last_submit)}`:'<span class="muted">未提交</span>'}</td><td><div class="row">${draft&&own?btn('编辑','student-edit',s.id)+btn('删除','student-delete',s.id,'danger small'):''}${monitor&&s.ip?btn('解除绑定','unlock',s.id):''}</div></td></tr>`).join('')||empty(6)}</tbody></table></div><div class="row pagination"><span>共 ${S.count} 位考生 · 第 ${S.page} / ${S.pages} 页 · ${date(S.server_time)} 更新</span><div class="row">${btn('上一页','page',Math.max(1,S.page-1))}${btn('下一页','page',Math.min(S.pages,S.page+1))}</div></div></section><section class="panel"><h2>考试通知</h2><div id="notices">${notices()}</div>${monitor?'<form data-op="notice_add"><label for="notice-body">新通知</label><textarea id="notice-body" name="body" maxlength="2000" required placeholder="填写考试提醒或补充说明"></textarea><button class="submit" type="submit">发布通知</button></form>':''}</section><p class="muted" id="network"></p>`;
}
function renderStudent(){
 const u=S.user,e=S.exam;
 $('#app').innerHTML=`<div class="eyebrow">MY EXAM / 考生工作台</div><div class="heading"><div><h1>${esc(e.name)}</h1><span class="muted">${esc(u.class_name)} · ${esc(u.number)} · ${esc(u.name)}</span></div>${badge(e)}</div><div class="callout">已绑定 IP：<b class="mono">${esc(u.ip)}</b>。请在本机完成考试；需要更换电脑时联系监考教师。</div><div class="split"><section class="panel"><h2>01 / 下载试卷</h2><p class="muted">请仔细阅读试卷要求，按要求完成后提交答案文件。</p>${e.paper_name?download('paper',e.id,'↓ '+esc(e.paper_name)):'<p class="muted">教师尚未上传试卷</p>'}</section><section class="panel"><h2>02 / 提交答案</h2><p class="muted">允许范围 ${sizes(S.config.min_bytes)} — ${sizes(S.config.max_bytes)}。同名文件覆盖旧版本，不同名称分别保留。</p><form data-op="submit"><label for="answer-file">选择答案文件</label><input id="answer-file" name="file" type="file" required><button class="submit" type="submit">上传并确认提交</button></form></section></div><section class="panel"><div class="heading"><h2>已提交文件</h2>${btn('刷新记录','refresh')}</div><div class="table-wrap"><table><thead><tr><th>文件名</th><th>大小</th><th>最后提交</th><th>SHA-256 校验值</th><th>操作</th></tr></thead><tbody>${S.files.map(f=>`<tr><td>${esc(f.name)}</td><td>${sizes(f.size)}</td><td>${date(f.updated)}</td><td class="mono hash">${esc(f.sha256)}</td><td>${download('file',f.id,'下载核对')}</td></tr>`).join('')||empty(5,'还没有提交文件。上传成功后请在这里核对。')}</tbody></table></div></section><section class="panel"><div class="heading"><h2>考试通知</h2><small class="muted" id="last-sync">通知自动同步</small></div><div id="notices">${notices()}</div></section><p id="network"></p>`;
}
function renderUsers(){
 $('#app').innerHTML=`<div class="eyebrow">PEOPLE / 帐号管理</div><div class="heading"><div><h1>教师与管理员</h1><span class="muted">教师帐号由管理员创建，可赋予系统管理员权限。</span></div>${btn('＋ 新建教师','user-new','','')}</div><section class="panel"><div class="table-wrap"><table><thead><tr><th>用户名</th><th>姓名</th><th>权限</th><th>操作</th></tr></thead><tbody>${S.users.map(u=>`<tr><td>${esc(u.username)}</td><td>${esc(u.name)}</td><td><span class="badge ${u.is_admin?'draft':''}">${u.is_admin?'教师 + 管理员':'教师'}</span></td><td>${btn('编辑','user-edit',u.id)} ${btn('删除','user-delete',u.id,'danger small')}</td></tr>`).join('')||empty(4)}</tbody></table></div></section><div class="callout">系统中存在管理员教师时，默认 admin/admin 入口失效。修改帐号或权限将使该帐号现有会话失效。</div>`;
}
function renderConfig(){
 const c=S.config;
 $('#app').innerHTML=`<div class="eyebrow">SETTINGS / 系统设置</div><div class="heading"><div><h1>系统配置</h1><span class="muted">配置将持久保存，对所有考试生效。</span></div></div><section class="panel"><form data-op="config"><div class="split"><div>${input('period','后台检查及通知同步周期（秒，1—60）',c.period,'number')}${input('page_size','每页考生数量（5—100）',c.page_size,'number')}${input('threshold','手动开启考试的前后偏差（分钟，0—1440）',c.threshold,'number')}</div><div>${input('min_bytes','学生答案文件最小字节数（含边界）',c.min_bytes,'number')}${input('max_bytes','学生答案文件最大字节数（最多100MiB）',c.max_bytes,'number')}${check('teacher_cleanup','允许主考教师清理及删除自己的考试',c.teacher_cleanup)}</div></div><button class="submit" type="submit">保存全局配置</button></form></section><div class="callout">手动开启需在计划时间前后允许偏差内；自动开启会在后台周期检查时触发。若已有考试进行中，下一场等待其结束。</div>`;
}
function renderAudit(){
 $('#app').innerHTML=`<div class="eyebrow">ACTIVITY / 操作记录</div><div class="heading"><div><h1>操作日志</h1><span class="muted">最近的操作记录；数据库保留完整历史。</span></div>${btn('刷新','refresh')}</div><section class="panel table-wrap"><table><thead><tr><th>时间</th><th>操作者</th><th>操作</th><th>对象</th></tr></thead><tbody>${S.audit.map(a=>`<tr><td>${date(a.created)}</td><td>${esc(a.actor)}</td><td>${esc(a.action)}</td><td>${esc(a.detail)}</td></tr>`).join('')||empty(4)}</tbody></table></section>`;
}
function modal(title,html,op,extra={}){
 $('#dialog-content').innerHTML=`<h2>${esc(title)}</h2><form data-op="${op}" id="modal-form">${html}<p class="error-text" role="alert"></p><button class="submit" type="submit">确认${['clean','exam_delete','student_delete','user_delete','close'].includes(op)?'操作':'保存'}</button></form>`;
 $('#modal-form')._extra=extra;$('#dialog').showModal();
}
const localTime=t=>{const d=new Date(t*1000);return new Date(d.getTime()-d.getTimezoneOffset()*60000).toISOString().slice(0,16)};
function examForm(e={name:'',start:Date.now()/1000,auto:false}){return input('name','考试名称',e.name)+input('start_local','计划开始时间（本机时区）',localTime(e.start),'datetime-local')+check('auto','到时自动开启',e.auto)}
async function post(data,upload=null){
 let options;
 data={...data,csrf:S.user.csrf,...(eid?{exam:eid}:{})};
 if(upload){const f=new FormData();for(const [k,v]of Object.entries(data))f.append(k,String(v));f.append('file',upload);options={method:'POST',body:f}}
 else options={method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)};
 return api('/api/action',options);
}
document.addEventListener('click',async ev=>{
 const el=ev.target.closest('[data-act]');if(!el)return;const act=el.dataset.act,id=el.dataset.id;
 try{
  if(act==='role'){loginRole=id;renderLogin()}
  else if(act==='nav'){view=id;eid=null;await sync()}
  else if(act==='exam'){eid=Number(id);view='exams';query={q:'',filter:'all',page:1};await sync()}
  else if(act==='back'){eid=null;await sync()}
  else if(act==='refresh'){await sync();toast('数据已更新')}
  else if(act==='page'){query.page=Number(id);await sync()}
  else if(act==='filter'){query={q:'',filter:id,page:1};await sync()}
  else if(act==='new-exam')modal('新建考试',examForm(),'exam_create');
  else if(act==='edit-exam')modal('编辑考试',examForm(S.exam),'exam_edit');
  else if(act==='password')modal('修改密码',input('old','原密码','','password')+input('new','新密码（至少8字符）','','password'),'password');
  else if(act==='user-new'||act==='user-edit'){
   const u=act==='user-edit'?S.users.find(x=>x.id===Number(id)):{};
   modal(act==='user-edit'?'编辑教师':'新建教师',input('username','用户名',u.username||'')+input('name','教师姓名',u.name||'')+input('password',u.id?'新密码（留空保留原密码）':'初始密码（至少8字符）','','password',!u.id)+check('is_admin','授予系统管理员权限',u.is_admin),'user_save',{id:u.id||0});
  }else if(act==='student-new'||act==='student-edit'){
   const s=act==='student-edit'?S.students.find(x=>x.id===Number(id)):{};
   modal(s.id?'编辑考生':'添加考生',input('number','学号',s.number||'')+input('name','姓名',s.name||'')+input('class_name','班级',s.class_name||''),'student_save',{id:s.id||0});
  }else if(act==='template'){
   const a=document.createElement('a'),url=URL.createObjectURL(new Blob(['\ufeff学号,姓名,班级\r\n20260001,张三,计科一班\r\n20260002,李四,计科一班\r\n'],{type:'text/csv;charset=utf-8'}));a.href=url;a.download='学生名单模板.csv';a.click();setTimeout(()=>URL.revokeObjectURL(url),2000);
  }else if(act==='logout'){await post({op:'logout'});eid=null;view='exams';await sync()}
  else{
   const ops={start:['开启考试','学生将可以登录。系统同一时间只能开启一场考试。','start'],close:['结束考试','结束后学生立即无法上传、下载或登录。请先核对提交情况。','close'],unlock:['解除 IP 绑定','该学生旧会话将立即失效，需要重新登录。','unlock'],'notice-delete':['删除通知','确认删除这条通知？','notice_delete'],'student-delete':['删除考生','确认删除这位考生？','student_delete'],'user-delete':['删除教师','确认删除此教师帐号？仍有考试的教师不能删除。','user_delete'],'confirm-backup':['确认备份','请先打开下载的 ZIP，核对答卷、提交记录与校验清单，并确认已保存到安全位置。','confirm_backup'],clean:['清理考试','此操作会永久移除名单、绑定、通知、提交记录、试卷及答案原始文件。必须先完成下载并确认备份。','clean'],'exam-delete':['删除考试','此操作会删除已清理的考试条目。','exam_delete']};
   if(ops[act]){const [title,tip,op]=ops[act];modal(title,`<p>${tip}</p>`,op,id?{id:Number(id)}:{})}
  }
 }catch(e){toast(e.message,true)}
});
document.addEventListener('submit',async ev=>{
 const form=ev.target;if(!(form instanceof HTMLFormElement))return;ev.preventDefault();
 const button=form.querySelector('[type=submit]');if(button)button.disabled=true;
 try{
  const data=Object.fromEntries(new FormData(form));
  if(form.id==='login'){
   await api('/api/login',{method:'POST',headers:{'Content-Type':'application/json','X-Exam-Request':'1'},body:JSON.stringify({...data,role:loginRole})});eid=null;view='exams';await sync();return;
  }
  if(form.id==='search'){query={...data,page:1};await sync();return}
  const op=form.dataset.op;if(!op)return;
  const upload=data.file;delete data.file;
  for(const key of ['auto','is_admin','teacher_cleanup'])if(form.elements.namedItem(key))data[key]=form.elements.namedItem(key).checked;
  if(data.start_local){data.start=new Date(data.start_local).getTime()/1000;delete data.start_local}
  const result=await post({...data,...form._extra,op},upload);
  if($('#dialog').open)$('#dialog').close();
  if(op==='exam_create'){eid=result.id;view='exams'}
  if(op==='exam_delete'){eid=null}
  if(['password','logout'].includes(op)){eid=null;view='exams'}
  if(op==='notice_add')form.reset();
  toast(op==='roster'?`成功导入 ${result.count} 位考生`:op==='submit'?'答案已保存，请核对下方文件列表':'操作成功');
  await sync();
 }catch(e){const err=form.querySelector('.error-text');if(err)err.textContent=e.message;toast(e.message,true)}
 finally{if(button)button.disabled=false}
});
$('#cancel-dialog').addEventListener('click',()=>$('#dialog').close());
sync();
