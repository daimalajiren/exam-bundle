<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>考试管理(全部)</title>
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
    <li class="active"><a href="${pageContext.request.contextPath}/admin/exams">考试管理</a></li>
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

<div class="page-header"><h3>全部考试</h3></div>
<table class="table table-bordered table-striped">
 <tr><th>ID</th><th>考试名称</th><th>创建教师</th><th>计划开始</th><th>状态</th><th>应考人数</th><th>操作</th></tr>
 <c:forEach items="${rows}" var="r">
  <tr>
    <td>${r.exam.id}</td><td>${r.exam.ename}</td><td>${r.creatorName}</td>
    <td>${r.exam.etimeText}</td>
    <td><span class="label ${r.exam.ecleared ? 'label-default' : (r.exam.efinish ? 'label-danger' : (r.exam.eactive ? 'label-success' : 'label-warning'))}">${r.exam.stateText}</span></td>
    <td>${r.studentCount}</td>
    <td>
      <c:if test="${r.exam.efinish and not r.exam.ecleared}">
      <form style="display:inline" action="${pageContext.request.contextPath}/admin/exam/clear" method="post" onsubmit="return confirm('确认清理该考试全部学生/绑定/提交数据及文件?');">
        <input type="hidden" name="id" value="${r.exam.id}"><button class="btn btn-xs btn-warning" type="submit">清理数据</button>
      </form></c:if>
      <c:if test="${r.exam.ecleared or (r.exam.efinish and r.exam.ecleared)}">
      <form style="display:inline" action="${pageContext.request.contextPath}/admin/exam/delete" method="post" onsubmit="return confirm('确认删除该考试?');">
        <input type="hidden" name="id" value="${r.exam.id}"><button class="btn btn-xs btn-danger" type="submit">删除</button>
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