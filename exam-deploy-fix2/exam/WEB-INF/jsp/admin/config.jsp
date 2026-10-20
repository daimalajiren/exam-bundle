<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>系统全局配置</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa} .wrap{max-width:1100px;margin:0 auto}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/admin/main">上机考试管理系统·管理员</a></div>
  <ul class="nav navbar-nav">
    <li ><a href="${pageContext.request.contextPath}/admin/main">主控台</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/teachers">教师账号</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/exams">考试管理</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/admin/config">系统配置</a></li>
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

<div class="page-header"><h3>系统全局配置</h3></div>
<form class="form-horizontal" action="${pageContext.request.contextPath}/admin/config/update" method="post">
 <table class="table table-bordered">
  <tr><th>配置项</th><th>值</th><th>说明</th></tr>
  <c:forEach items="${configs}" var="c">
   <tr>
    <td><code>${c.name}</code></td>
    <td style="width:240px"><input class="form-control" name="${c.name}" value="${c.value}"></td>
    <td>${c.note}</td>
   </tr>
  </c:forEach>
 </table>
 <button class="btn btn-primary" type="submit">保存配置</button>
</form>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body>
</html>