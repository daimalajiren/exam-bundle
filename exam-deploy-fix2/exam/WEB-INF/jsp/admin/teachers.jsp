<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>教师账号管理</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa} .wrap{max-width:1100px;margin:0 auto}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/admin/main">上机考试管理系统·管理员</a></div>
  <ul class="nav navbar-nav">
    <li ><a href="${pageContext.request.contextPath}/admin/main">主控台</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/admin/teachers">教师账号</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/exams">考试管理</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/config">系统配置</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/password">修改口令</a></li>
  </ul>
  <ul class="nav navbar-nav navbar-right">
    <li><a>欢迎，${sessionScope.adminName}</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<div class="page-header"><h3>教师账号管理 <a class="btn btn-primary btn-sm pull-right" href="${pageContext.request.contextPath}/admin/teacher/edit">+ 新增教师</a></h3></div>
<table class="table table-bordered table-striped">
 <tr><th>ID</th><th>登录名</th><th>姓名</th><th>角色</th><th>操作</th></tr>
 <c:forEach items="${teachers}" var="t">
  <tr>
    <td>${t.id}</td><td>${t.tname}</td><td>${t.tfullname}</td>
    <td><c:choose><c:when test="${t.tadmin}"><span class="label label-danger">管理员</span></c:when><c:otherwise><span class="label label-default">教师</span></c:otherwise></c:choose></td>
    <td>
      <a class="btn btn-xs btn-info" href="${pageContext.request.contextPath}/admin/teacher/edit?id=${t.id}">编辑</a>
      <c:if test="${not t.tadmin}">
      <form style="display:inline" action="${pageContext.request.contextPath}/admin/teacher/delete" method="post" onsubmit="return confirm('确认删除该教师账号?');">
        <input type="hidden" name="id" value="${t.id}"><button class="btn btn-xs btn-danger" type="submit">删除</button>
      </form></c:if>
    </td>
  </tr>
 </c:forEach>
</table>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body>
</html>