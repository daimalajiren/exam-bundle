<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<title>上机考试管理系统 - 登录</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
<style>
 body{background:#eef2f7;padding-top:60px}
 .login-card{max-width:420px;margin:0 auto}
 .brand{text-align:center;margin-bottom:18px}
 .brand h3{color:#1a5276}
 .tab-content{padding:22px;background:#fff;border:1px solid #ddd;border-top:none;border-radius:0 0 6px 6px}
 .nav-tabs>li>a{cursor:pointer}
</style>
</head>
<body>
<div class="container">
  <div class="brand"><h3>上机考试管理系统</h3><p class="text-muted">河南大学计算机与信息工程学院 · 创新项目实践</p></div>
  <div class="login-card">
    <ul class="nav nav-tabs" id="myTab">
      <li id="tab-admin"><a href="#pane-admin" data-toggle="tab">管理员</a></li>
      <li id="tab-teacher"><a href="#pane-teacher" data-toggle="tab">教师</a></li>
      <li id="tab-student"><a href="#pane-student" data-toggle="tab">学生</a></li>
    </ul>
    <div class="tab-content">
      <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>
      <div class="tab-pane" id="pane-admin">
        <form action="${pageContext.request.contextPath}/admin/login" method="post">
          <div class="form-group"><input type="text" name="tname" class="form-control" placeholder="管理员用户名" required></div>
          <div class="form-group"><input type="password" name="tpass" class="form-control" placeholder="口令" required></div>
          <button class="btn btn-primary btn-block" type="submit">登 录</button>
        </form>
      </div>
      <div class="tab-pane" id="pane-teacher">
        <form action="${pageContext.request.contextPath}/teacher/login" method="post">
          <div class="form-group"><input type="text" name="tname" class="form-control" placeholder="教师用户名" required></div>
          <div class="form-group"><input type="password" name="tpass" class="form-control" placeholder="口令" required></div>
          <button class="btn btn-primary btn-block" type="submit">登 录</button>
        </form>
      </div>
      <div class="tab-pane" id="pane-student">
        <form action="${pageContext.request.contextPath}/student/login" method="post">
          <div class="form-group"><input type="text" name="sno" class="form-control" placeholder="学号" required></div>
          <div class="form-group"><input type="text" name="sname" class="form-control" placeholder="姓名" required></div>
          <p class="text-muted small">说明：仅在考试开启后可登录，登录后自动绑定本机IP；如更换计算机请联系监考教师解锁。</p>
          <button class="btn btn-success btn-block" type="submit">登 录</button>
        </form>
      </div>
    </div>
  </div>
</div>
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.min.js"></script>
<script>
 var tab = "${tab}";
 if (tab === "admin") { $("#tab-admin").addClass("active"); $("#pane-admin").addClass("active"); }
 else if (tab === "teacher") { $("#tab-teacher").addClass("active"); $("#pane-teacher").addClass("active"); }
 else if (tab === "student") { $("#tab-student").addClass("active"); $("#pane-student").addClass("active"); }
 else { $("#tab-admin").addClass("active"); $("#pane-admin").addClass("active"); }
</script>
</body>
</html>
