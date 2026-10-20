<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>上机考试管理系统 - 学生端</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa}.wrap{max-width:1000px;margin:0 auto}.notice-box{max-height:180px;overflow:auto;background:#fffbe6;border:1px solid #ffe58f;border-radius:4px;padding:8px}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/student/main">上机考试管理系统·学生</a></div>
  <ul class="nav navbar-nav navbar-right">
    <li><a>${student.sno} ${student.sname}</a></li>
    <li><a href="${pageContext.request.contextPath}/student/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<c:choose>
 <c:when test="${ended}">
  <div class="panel panel-default" style="margin-top:20px"><div class="panel-body text-center" style="padding:40px">
    <h3>当前没有进行中的考试，或本场考试已结束</h3>
    <p class="text-muted">如已到考试时间仍无法进入，请联系监考教师。</p>
    <a class="btn btn-default" href="${pageContext.request.contextPath}/student/logout">返回登录页</a>
  </div></div>
 </c:when>
 <c:otherwise>
  <div class="page-header"><h3>${exam.ename}</h3>
    <p class="text-muted">计划开始 ${exam.etimeText} ｜ 实际开启 ${exam.estarttimeText} ｜ 你的IP：${sessionScope.studentIp}</p>
  </div>
  <div class="row">
    <div class="col-md-5">
      <div class="panel panel-primary"><div class="panel-heading">试卷下载</div><div class="panel-body">
        <c:choose><c:when test="${hasPaper}">
          <a class="btn btn-primary" href="${pageContext.request.contextPath}/student/paper">下载试卷</a>
        </c:when><c:otherwise><p class="text-muted">教师尚未上传试卷。</p></c:otherwise></c:choose>
      </div></div>
      <div class="panel panel-warning"><div class="panel-heading">教师通知（每5秒自动刷新）</div>
        <div class="panel-body"><div class="notice-box" id="noticeBox">加载中...</div></div></div>
    </div>
    <div class="col-md-7">
      <div class="panel panel-success"><div class="panel-heading">提交答案</div><div class="panel-body">
        <form action="${pageContext.request.contextPath}/student/upload" method="post" enctype="multipart/form-data">
          <p class="text-muted small">可一次选择多个文件；可多次提交，同名文件将被覆盖；请勿在考试结束前关闭页面。</p>
          <input type="file" name="file" multiple required>
          <button class="btn btn-success" type="submit">上传提交</button>
        </form>
      </div></div>
      <div class="panel panel-default"><div class="panel-heading">我已提交的文件</div>
        <div class="panel-body">
          <table class="table table-condensed table-bordered">
            <tr><th>文件名</th><th>大小(字节)</th><th>修改时间</th><th></th></tr>
            <c:forEach items="${files}" var="f">
              <tr><td>${f.name}</td><td>${f.size}</td><td>${f.modified}</td>
                <td><a class="btn btn-xs btn-info" href="${pageContext.request.contextPath}/student/file?name=${f.name}">下载</a></td></tr>
            </c:forEach>
            <c:if test="${empty files}"><tr><td colspan="4" class="text-muted">尚未提交任何文件</td></tr></c:if>
          </table>
        </div></div>
    </div>
  </div>
 </c:otherwise>
</c:choose>
</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script>
 function refreshNotices(){ $("#noticeBox").load("${pageContext.request.contextPath}/student/notices"); }
 function checkStatus(){
   $.get("${pageContext.request.contextPath}/student/status", function(r){
     if (r !== "1") { clearInterval(t1); clearInterval(t2); alert("考试已结束，页面即将刷新"); location.reload(); }
   });
 }
 var t1 = window.setInterval(refreshNotices, 5000);
 var t2 = window.setInterval(checkStatus, 8000);
 refreshNotices();
</script>
</body>
</html>
