<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:choose>
 <c:when test="${empty notices}"><span class="text-muted">暂无通知</span></c:when>
 <c:otherwise>
  <ul style="margin:0;padding-left:16px">
   <c:forEach items="${notices}" var="n"><li>${n.content} <span class="text-muted small">(${n.ntimeText})</span></li></c:forEach>
  </ul>
 </c:otherwise>
</c:choose>
