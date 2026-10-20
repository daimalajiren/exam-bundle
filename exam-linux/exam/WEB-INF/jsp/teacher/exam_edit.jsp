<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh">
<head><meta charset="UTF-8"><title>编辑考试</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa}.wrap{max-width:1100px;margin:0 auto}</style></head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/teacher/main">上机考试管理系统·教师</a></div>
  <ul class="nav navbar-nav">
    <li ><a href="${pageContext.request.contextPath}/teacher/main">主页</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/teacher/exams">我的考试</a></li>
    <li ><a href="${pageContext.request.contextPath}/teacher/exam/create">新建考试</a></li>
    <li ><a href="${pageContext.request.contextPath}/teacher/password">修改口令</a></li>
  </ul>
  <ul class="nav navbar-nav navbar-right">
    <li><a>欢迎，${sessionScope.teacherName}</a></li>
    <li><a href="${pageContext.request.contextPath}/teacher/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<div class="page-header"><h3>编辑考试：${exam.ename} <span class="label label-warning">${exam.stateText}</span></h3></div>
<div class="row">
 <div class="col-md-6">
  <div class="panel panel-default"><div class="panel-heading">基本信息</div><div class="panel-body">
   <form action="${pageContext.request.contextPath}/teacher/exam/update" method="post">
    <input type="hidden" name="id" value="${exam.id}">
    <div class="form-group"><label>考试名称</label><input class="form-control" name="ename" value="${exam.ename}" required></div>
    <div class="form-group"><label>开始时间(yyyy-MM-dd HH:mm)</label><input class="form-control" name="etime" value="${etimeText}" required></div>
    <div class="form-group"><label class="checkbox-inline"><input type="checkbox" name="autostart" <c:if test="${exam.eautostart}">checked</c:if>> 自动开始</label></div>
    <button class="btn btn-primary btn-sm" type="submit">保存</button>
   </form>
  </div></div>
  <div class="panel panel-default"><div class="panel-heading">试卷</div><div class="panel-body">
    <c:choose><c:when test="${empty exam.epaper}"><p class="text-muted">尚未上传试卷</p></c:when>
    <c:otherwise><p>当前试卷：${exam.epaper} <a href="${pageContext.request.contextPath}/teacher/exam/paper?id=${exam.id}">下载</a></p></c:otherwise></c:choose>
    <form action="${pageContext.request.contextPath}/teacher/exam/paper/upload" method="post" enctype="multipart/form-data">
      <input type="hidden" name="id" value="${exam.id}">
      <input type="file" name="file" required>
      <button class="btn btn-warning btn-sm" type="submit">上传/覆盖试卷</button>
    </form>
  </div></div>
 </div>
 <div class="col-md-6">
  <div class="panel panel-default"><div class="panel-heading">学生名单（${fn:length(students)}人）</div><div class="panel-body">
    <table class="table table-condensed table-bordered">
      <tr><th>学号</th><th>姓名</th><th>班级</th><th></th></tr>
      <c:forEach items="${students}" var="st">
       <tr><td>${st.sno}</td><td>${st.sname}</td><td>${st.sclass}</td>
        <td><form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/student/delete" method="post" onsubmit="return confirm('确认删除?');">
          <input type="hidden" name="id" value="${exam.id}"><input type="hidden" name="sid" value="${st.id}">
          <button class="btn btn-xs btn-danger" type="submit">删</button></form></td></tr>
      </c:forEach>
    </table>
    <form class="form-inline" action="${pageContext.request.contextPath}/teacher/exam/student/add" method="post">
      <input type="hidden" name="id" value="${exam.id}">
      <input class="form-control input-sm" name="sno" placeholder="学号" required>
      <input class="form-control input-sm" name="sname" placeholder="姓名" required>
      <input class="form-control input-sm" name="sclass" placeholder="班级">
      <button class="btn btn-success btn-sm" type="submit">手工添加</button>
    </form>
    <form style="margin-top:8px" action="${pageContext.request.contextPath}/teacher/exam/student/import" method="post" enctype="multipart/form-data">
      <input type="hidden" name="id" value="${exam.id}">
      <input type="file" name="file" accept=".xls,.csv" required>
      <button class="btn btn-info btn-sm" type="submit">批量导入(.xls/.csv)</button>
      <span class="help-block small">格式：第一行表头 学号,姓名,班级；仅支持 Excel2003(.xls) 或 CSV(UTF-8)。</span>
    </form>
  </div></div>
 </div>
</div>
<a class="btn btn-default" href="${pageContext.request.contextPath}/teacher/exams">← 返回考试列表</a>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body></html>