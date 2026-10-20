<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>管理员主控台</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa} .wrap{max-width:1100px;margin:0 auto}</style>
</head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/admin/main">上机考试管理系统·管理员</a></div>
  <ul class="nav navbar-nav">
    <li class="active"><a href="${pageContext.request.contextPath}/admin/main">主控台</a></li>
    <li ><a href="${pageContext.request.contextPath}/admin/teachers">教师账号</a></li>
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

<div class="page-header"><h3>管理员主控台 <small>${sessionScope.adminName}</small></h3></div>
<div class="row">
  <div class="col-sm-4">
    <div class="panel panel-primary"><div class="panel-heading">教师账号数（非管理员）</div>
      <div class="panel-body text-center"><h2>${teacherCount}</h2><a href="${pageContext.request.contextPath}/admin/teachers">管理教师账号 →</a></div></div>
  </div>
  <div class="col-sm-4">
    <div class="panel panel-success"><div class="panel-heading">考试总数</div>
      <div class="panel-body text-center"><h2>${examCount}</h2><a href="${pageContext.request.contextPath}/admin/exams">查看/清理考试 →</a></div></div>
  </div>
  <div class="col-sm-4">
    <div class="panel panel-warning"><div class="panel-heading">全局配置</div>
      <div class="panel-body text-center"><a href="${pageContext.request.contextPath}/admin/config">考试时间偏差/上传限制等 →</a></div></div>
  </div>
</div>
<div class="panel panel-default">
 <div class="panel-heading">管理员职责说明</div>
 <div class="panel-body">
   <ol>
     <li>管理教师账号：创建/编辑/删除教师登录账号；</li>
     <li>考试管理：查看全部考试，清理已结束考试的数据（须教师先打包下载答卷），删除已清理考试；</li>
     <li>系统配置：允许手动开启考试的时间偏差、上传文件大小上下限、是否允许教师清理删除考试、自动开考检查间隔等。</li>
   </ol>
 </div>
</div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body>
</html>