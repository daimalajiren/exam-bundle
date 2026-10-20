<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>新建考试</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/form-fix.css">
<style>body{padding-top:60px;background:#f5f7fa}.wrap{max-width:1100px;margin:0 auto}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/teacher/main">上机考试管理系统·教师</a></div>
  <ul class="nav navbar-nav">
    <li><a href="${pageContext.request.contextPath}/teacher/main">主页</a></li>
    <li><a href="${pageContext.request.contextPath}/teacher/exams">我的考试</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/teacher/exam/create">新建考试</a></li>
    <li><a href="${pageContext.request.contextPath}/teacher/password">修改口令</a></li>
  </ul>
  <ul class="nav navbar-nav navbar-right">
    <li><a>欢迎，${sessionScope.teacherName}</a></li>
    <li><a href="${pageContext.request.contextPath}/teacher/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<div class="form-card">
  <h3 class="form-title">新建考试</h3>
  <form action="${pageContext.request.contextPath}/teacher/exam/save" method="post">
    <div class="form-row">
      <label for="ename">考试名称</label>
      <div class="field"><input id="ename" class="form-control" name="ename" required placeholder="例如：Java程序设计上机考试"></div>
    </div>
    <div class="form-row">
      <label for="etime">开始时间</label>
      <div class="field"><input id="etime" class="form-control" name="etime" required placeholder="yyyy-MM-dd HH:mm，如 2026-09-08 14:00"></div>
    </div>
    <div class="form-row">
      <label>自动开始</label>
      <div class="field"><label class="checkbox-inline"><input type="checkbox" name="autostart"> 到达开始时间后自动开启</label></div>
    </div>
    <div class="form-row">
      <label for="etype">考试类型</label>
      <div class="field"><input id="etype" class="form-control" name="etype" placeholder="可选，如 期末/随堂"></div>
    </div>
    <div class="form-actions">
      <button class="btn btn-primary" type="submit">创建</button>
      <a class="btn btn-default" href="${pageContext.request.contextPath}/teacher/exams">返回列表</a>
    </div>
  </form>
</div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>
</body>
</html>
