<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>修改口令</title>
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
    <li><a href="${pageContext.request.contextPath}/admin/teachers">教师账号</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/exams">考试管理</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/config">系统配置</a></li>
    <li class="active"><a href="${pageContext.request.contextPath}/admin/password">修改口令</a></li>
  </ul>
  <ul class="nav navbar-nav navbar-right">
    <li><a>欢迎，${sessionScope.adminName}</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/logout">退出</a></li>
  </ul>
 </div>
</nav>
<div class="container wrap">
<c:if test="${not empty msg}"><div class="alert alert-info" style="margin-top:12px">${msg}</div></c:if>

<div class="form-card" style="max-width:620px">
  <h3 class="form-title">修改口令</h3>
  <form action="${pageContext.request.contextPath}/admin/password/save" method="post">
    <div class="form-row">
      <label for="oldpass">原口令</label>
      <div class="field"><input id="oldpass" class="form-control" type="password" name="oldpass" required></div>
    </div>
    <div class="form-row">
      <label for="newpass">新口令</label>
      <div class="field"><input id="newpass" class="form-control" type="password" name="newpass" required>
        <p class="help-block" style="margin:6px 0 0;color:#888;font-size:12px">新口令长度不少于 6 位</p></div>
    </div>
    <div class="form-actions">
      <button class="btn btn-primary" type="submit">保存</button>
      <a class="btn btn-default" href="${pageContext.request.contextPath}/admin/main">返回</a>
    </div>
  </form>
</div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>
</body>
</html>
