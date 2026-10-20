<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head><meta charset="UTF-8"><title>我的考试</title>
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

<div class="page-header"><h3>我的考试 <a class="btn btn-primary btn-sm pull-right" href="${pageContext.request.contextPath}/teacher/exam/create">+ 新建考试</a></h3></div>
<c:if test="${not empty activeExam}">
 <div class="alert alert-success">当前有进行中的考试：<strong>${activeExam.ename}</strong>
   <a href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${activeExam.id}">进入考中监控 →</a></div>
</c:if>
<table class="table table-bordered table-striped">
 <tr><th>考试名称</th><th>计划开始</th><th>实际开启</th><th>状态</th><th>试卷</th><th>应考人数</th><th>操作</th></tr>
 <c:forEach items="${rows}" var="r">
  <tr>
    <td>${r.exam.ename}</td><td>${r.exam.etimeText}</td><td>${r.exam.estarttimeText}</td>
    <td><span class="label ${r.exam.ecleared ? 'label-default' : (r.exam.efinish ? 'label-danger' : (r.exam.eactive ? 'label-success' : 'label-warning'))}">${r.exam.stateText}</span></td>
    <td><c:choose><c:when test="${empty r.exam.epaper}"><span class="text-muted">未上传</span></c:when><c:otherwise>${r.exam.epaper}</c:otherwise></c:choose></td>
    <td>${r.studentCount}</td>
    <td>
      <c:if test="${not r.exam.eactive and not r.exam.efinish}">
        <a class="btn btn-xs btn-info" href="${pageContext.request.contextPath}/teacher/exam/edit?id=${r.exam.id}">编辑</a>
        <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/start" method="post" onsubmit="return confirm('确认开启该考试? 开启后学生即可登录');">
          <input type="hidden" name="id" value="${r.exam.id}"><button class="btn btn-xs btn-success" type="submit">开启</button></form>
      </c:if>
      <c:if test="${r.exam.eactive}">
        <a class="btn btn-xs btn-success" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${r.exam.id}">监控</a>
        <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/finish" method="post" onsubmit="return confirm('确认结束考试? 结束后学生不能登录/提交!');">
          <input type="hidden" name="id" value="${r.exam.id}"><button class="btn btn-xs btn-danger" type="submit">结束考试</button></form>
      </c:if>
      <c:if test="${r.exam.efinish}">
        <a class="btn btn-xs btn-primary" href="${pageContext.request.contextPath}/teacher/exam/after?id=${r.exam.id}">考后管理</a>
      </c:if>
      <c:if test="${not r.exam.eactive and not r.exam.efinish}">
        <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/delete" method="post" onsubmit="return confirm('确认删除该考试?');">
          <input type="hidden" name="id" value="${r.exam.id}"><button class="btn btn-xs btn-danger" type="submit">删除</button></form>
      </c:if>
    </td>
  </tr>
 </c:forEach>
</table>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body></html>