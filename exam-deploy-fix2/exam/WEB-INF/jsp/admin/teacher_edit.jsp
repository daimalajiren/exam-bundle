<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>教师账号编辑</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/form-fix.css">
<style>body{padding-top:60px;background:#f5f7fa}.wrap{max-width:1100px;margin:0 auto}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/admin/main">上机考试管理系统·管理员</a></div>
  <ul class="nav navbar-nav">
    <li><a href="${pageContext.request.contextPath}/admin/main">主控台</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/admin/teachers">教师账号</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/exams">考试管理</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/config">系统配置</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/password">修改口令</a></li>
  </ul>
  <ul class="nav navbar-nav navbar-right">
    <li><a>欢迎，${sessionScope.adminName}</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<div class="form-card" style="max-width:700px">
  <h3 class="form-title"><c:choose><c:when test="${empty teacher}">新增教师账号</c:when><c:otherwise>编辑教师账号：${teacher.tname}</c:otherwise></c:choose></h3>
  <form action="${pageContext.request.contextPath}/admin/teacher/save" method="post">
    <input type="hidden" name="id" value="${teacher.id}">
    <div class="form-row">
      <label for="tname">登录名</label>
      <div class="field"><input id="tname" class="form-control" name="tname" value="${teacher.tname}" required <c:if test="${not empty teacher}">readonly</c:if>></div>
    </div>
    <div class="form-row">
      <label for="tpass">口令</label>
      <div class="field"><input id="tpass" class="form-control" type="password" name="tpass" placeholder="<c:choose><c:when test="${empty teacher}">至少6位</c:when><c:otherwise>留空则不修改</c:otherwise></c:choose>"></div>
    </div>
    <div class="form-row">
      <label for="fullname">姓名</label>
      <div class="field"><input id="fullname" class="form-control" name="fullname" value="${teacher.tfullname}"></div>
    </div>
    <div class="form-row">
      <label>角色</label>
      <div class="field"><label class="checkbox-inline"><input type="checkbox" name="admin" <c:if test="${teacher.tadmin}">checked</c:if>> 管理员</label></div>
    </div>
    <div class="form-actions">
      <button class="btn btn-primary" type="submit">保存</button>
      <a class="btn btn-default" href="${pageContext.request.contextPath}/admin/teachers">返回</a>
    </div>
  </form>
</div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>
</body>
</html>
