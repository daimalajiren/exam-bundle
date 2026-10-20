<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head><meta charset="UTF-8"><title>考后管理</title>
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

<div class="page-header"><h3>考后管理：${exam.ename} <span class="label label-danger">${exam.stateText}</span></h3>
 <p class="text-muted">创建教师：${creatorName} ｜ 应考 ${summary.total} ｜ 已提交 ${summary.submitted}</p>
</div>
<div class="row">
 <div class="col-sm-4"><div class="panel panel-primary"><div class="panel-heading">1. 打包下载答卷</div><div class="panel-body">
   <p>将学生提交文件打包为 zip，按 学号_姓名 分目录存放；下载后考试标记为“已归档”，方可清理。</p>
   <a class="btn btn-primary" href="${pageContext.request.contextPath}/teacher/exam/zip?id=${exam.id}">打包下载答卷(zip)</a>
 </div></div></div>
 <div class="col-sm-4"><div class="panel panel-info"><div class="panel-heading">2. 导出提交信息</div><div class="panel-body">
   <p>导出 班级/学号/姓名/最后提交时间 到 Excel(.xls)，便于评阅参考。</p>
   <a class="btn btn-info" href="${pageContext.request.contextPath}/teacher/exam/export?id=${exam.id}">导出提交信息(xls)</a>
 </div></div></div>
 <div class="col-sm-4"><div class="panel panel-warning"><div class="panel-heading">3. 清理与删除</div><div class="panel-body">
   <p><c:choose><c:when test="${exam.earchived}"><span class="text-success">已归档，可以清理。</span></c:when>
   <c:otherwise><span class="text-danger">请先打包下载答卷，再清理考试数据。</span></c:otherwise></c:choose></p>
   <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/clear" method="post" onsubmit="return confirm('确认清理该考试全部学生名单/绑定/提交记录及文件? 不可恢复!');">
     <input type="hidden" name="id" value="${exam.id}"><button class="btn btn-warning" type="submit">清理考试数据</button></form>
   <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/delete" method="post" onsubmit="return confirm('确认删除该考试?');">
     <input type="hidden" name="id" value="${exam.id}"><button class="btn btn-danger" type="submit">删除考试</button></form>
 </div></div></div>
</div>
<a class="btn btn-default" href="${pageContext.request.contextPath}/teacher/exams">← 返回考试列表</a>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body></html>