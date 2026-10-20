<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head><meta charset="UTF-8"><title>教师主页</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>body{padding-top:60px;background:#f5f7fa}.wrap{max-width:1100px;margin:0 auto}</style></head>
<body>
<nav class="navbar navbar-inverse navbar-fixed-top">
 <div class="container">
  <div class="navbar-header"><a class="navbar-brand" href="${pageContext.request.contextPath}/teacher/main">上机考试管理系统·教师</a></div>
  <ul class="nav navbar-nav">
    <li class="active"><a href="${pageContext.request.contextPath}/teacher/main">主页</a></li>
    <li ><a href="${pageContext.request.contextPath}/teacher/exams">我的考试</a></li>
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

<div class="page-header"><h3>教师主页 <small>${sessionScope.teacherName}</small></h3></div>
<div class="row">
 <div class="col-sm-5">
   <div class="panel panel-primary"><div class="panel-heading">我的考试数</div>
     <div class="panel-body text-center"><h2>${myCount}</h2><a href="${pageContext.request.contextPath}/teacher/exams">进入考试管理 →</a></div></div>
 </div>
 <div class="col-sm-7">
   <div class="panel panel-success"><div class="panel-heading">当前进行中的考试</div>
     <div class="panel-body">
       <c:choose>
        <c:when test="${empty activeExam}"><p class="text-muted">当前没有进行中的考试。</p></c:when>
        <c:otherwise>
          <p><strong>${activeExam.ename}</strong>（计划开始 ${activeExam.etimeText}）
          <a class="btn btn-xs btn-success" href="${pageContext.request.contextPath}/teacher/exam/monitor?id=${activeExam.id}">进入考中监控</a></p>
        </c:otherwise>
       </c:choose>
     </div></div>
 </div>
</div>
<div class="panel panel-default"><div class="panel-heading">功能说明</div><div class="panel-body">
 <p><b>考前</b>：新建考试 → 上传试卷（可多次，最后一次生效）→ 导入/添加学生名单（支持 .xls/.csv）→ 到点手动开启（自动开启须勾选并到计划时间自动开始）。</p>
 <p><b>考中</b>：所有教师可查看考试概况（已登录/未登录/已提交/未提交），可添加学生、解除个别学生 IP 绑定、发布/删除通知。</p>
 <p><b>考后</b>（创建教师）：结束考试后学生不可再操作；打包下载学生答卷（zip，按 学号_姓名 分目录）、导出提交信息（.xls）→ 清理数据 → 删除考试。</p>
</div></div>

</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>

</body></html>