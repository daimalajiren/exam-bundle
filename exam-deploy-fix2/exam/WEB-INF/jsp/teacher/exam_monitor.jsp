<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head><meta charset="UTF-8"><title>考中监控</title>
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

<c:set var="isCreator" value="${exam.ecreator == sessionScope.teacherId}"/>
<div class="page-header"><h3>考中监控：${exam.ename} <span class="label label-success">${exam.stateText}</span></h3>
 <p class="text-muted">创建教师：${creatorName} ｜ 计划开始 ${exam.etimeText} ｜ 实际开启 ${exam.estarttimeText}</p>
</div>
<div class="row">
 <div class="col-sm-2"><a class="btn btn-block btn-default" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${exam.id}&view=bound">已登录<br><span style="font-size:22px">${summary.bound}</span></a></div>
 <div class="col-sm-2"><a class="btn btn-block btn-default" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${exam.id}&view=unbound">未登录<br><span style="font-size:22px">${summary.unbound}</span></a></div>
 <div class="col-sm-2"><a class="btn btn-block btn-default" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${exam.id}&view=submitted">已提交<br><span style="font-size:22px">${summary.submitted}</span></a></div>
 <div class="col-sm-2"><a class="btn btn-block btn-default" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${exam.id}&view=unsubmitted">未提交<br><span style="font-size:22px">${summary.unsubmitted}</span></a></div>
 <div class="col-sm-2"><a class="btn btn-block btn-info" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${exam.id}">应考总数<br><span style="font-size:22px">${summary.total}</span></a></div>
 <div class="col-sm-2">
   <c:if test="${exam.eactive and isCreator}">
    <form action="${pageContext.request.contextPath}/teacher/exam/finish" method="post" onsubmit="return confirm('确认结束考试? 结束后学生不能登录/提交!');">
      <input type="hidden" name="id" value="${exam.id}"><button class="btn btn-block btn-danger" type="submit">结束考试</button></form>
   </c:if>
   <c:if test="${exam.efinish}"><a class="btn btn-block btn-primary" href="${pageContext.request.contextPath}/teacher/exam/after?id=${exam.id}">考后管理</a></c:if>
 </div>
</div>

<div class="panel panel-default" style="margin-top:14px">
 <div class="panel-heading">学生名单与解锁
   <form class="form-inline pull-right" action="${pageContext.request.contextPath}/teacher/exam/monitor" method="get">
     <input type="hidden" name="id" value="${exam.id}"><input type="hidden" name="view" value="bound">
     <input class="form-control input-sm" name="kw" value="${kw}" placeholder="按学号/姓名/IP搜索已登录">
     <button class="btn btn-sm btn-default" type="submit">搜索</button></form></div>
 <div class="panel-body">
  <c:choose>
   <c:when test="${empty rows}"><p class="text-muted">点击上方数字查看相应名单（当前：${empty view ? '概览' : view}）。</p></c:when>
   <c:otherwise>
    <table class="table table-condensed table-bordered">
      <tr>
        <c:if test="${view=='bound'}"><th>学号</th><th>姓名</th><th>班级</th><th>绑定IP</th><th>绑定时间</th><th>操作</th></c:if>
        <c:if test="${view=='unbound'}"><th>学号</th><th>姓名</th><th>班级</th><th>状态</th></c:if>
        <c:if test="${view=='submitted'}"><th>学号</th><th>姓名</th><th>班级</th><th>最后提交时间</th></c:if>
        <c:if test="${view=='unsubmitted'}"><th>学号</th><th>姓名</th><th>班级</th><th>状态</th></c:if>
      </tr>
      <c:forEach items="${rows}" var="r">
       <tr>
        <c:if test="${view=='bound'}"><td>${r.sno}</td><td>${r.sname}</td><td>${r.sclass}</td><td>${r.ip}</td><td>${r.btimeText}</td>
         <td><form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/unbind" method="post" onsubmit="return confirm('确认解除该学生IP绑定?');">
           <input type="hidden" name="id" value="${exam.id}"><input type="hidden" name="bindId" value="${r.bindId}">
           <button class="btn btn-xs btn-warning" type="submit">解锁</button></form></td></c:if>
        <c:if test="${view=='unbound'}"><td>${r.sno}</td><td>${r.sname}</td><td>${r.sclass}</td><td><span class="text-muted">未登录</span></td></c:if>
        <c:if test="${view=='submitted'}"><td>${r.sno}</td><td>${r.sname}</td><td>${r.sclass}</td><td>${r.stimeText}</td></c:if>
        <c:if test="${view=='unsubmitted'}"><td>${r.sno}</td><td>${r.sname}</td><td>${r.sclass}</td><td><span class="text-muted">未提交</span></td></c:if>
       </tr>
      </c:forEach>
    </table>
   </c:otherwise>
  </c:choose>
  <c:if test="${exam.eactive}">
   <hr>
   <form class="form-inline" action="${pageContext.request.contextPath}/teacher/exam/student/add" method="post">
     <input type="hidden" name="id" value="${exam.id}"><input type="hidden" name="from" value="monitor">
     <strong>临时添加学生：</strong>
     <input class="form-control input-sm" name="sno" placeholder="学号" required>
     <input class="form-control input-sm" name="sname" placeholder="姓名" required>
     <input class="form-control input-sm" name="sclass" placeholder="班级">
     <button class="btn btn-success btn-sm" type="submit">添加</button>
   </form>
  </c:if>
 </div>
</div>

<div class="panel panel-default">
 <div class="panel-heading">通知管理（学生端会实时显示）</div>
 <div class="panel-body">
  <c:if test="${exam.eactive}">
   <form class="form-inline" action="${pageContext.request.contextPath}/teacher/exam/notice/add" method="post">
     <input type="hidden" name="id" value="${exam.id}">
     <input class="form-control" name="content" placeholder="输入通知内容，如：请及时提交答案" required style="width:70%">
     <button class="btn btn-primary btn-sm" type="submit">发布</button>
   </form>
  </c:if>
  <ul style="margin-top:10px">
   <c:forEach items="${notices}" var="n">
    <li>${n.content} <span class="text-muted small">(${n.ntimeText})</span>
      <form style="display:inline" action="${pageContext.request.contextPath}/teacher/exam/notice/del" method="post">
        <input type="hidden" name="id" value="${exam.id}"><input type="hidden" name="noticeId" value="${n.id}">
        <button class="btn btn-xs btn-link" type="submit">删除</button></form></li>
   </c:forEach>
   <c:if test="${empty notices}"><li class="text-muted">暂无通知</li></c:if>
  </ul>
 </div>
</div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>
</body></html>