<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="gg-subnav admin-nav">
	<a href="${pageContext.request.contextPath}/admin/dashboard.do" class="${adminTab eq 'dashboard' ? 'active' : ''}">
		<i class="bi bi-graph-up-arrow"></i>매출·주문 현황
	</a>
	<a href="${pageContext.request.contextPath}/admin/events.do" class="${adminTab eq 'events' ? 'active' : ''}">
		<i class="bi bi-megaphone-fill"></i>이벤트·기획전 관리
	</a>
	<a href="${pageContext.request.contextPath}/admin/tags.do" class="${adminTab eq 'tags' ? 'active' : ''}">
		<i class="bi bi-tags-fill"></i>장르·품목 카테고리 관리
	</a>
	<a href="${pageContext.request.contextPath}/admin/members.do" class="${adminTab eq 'members' ? 'active' : ''}">
		<i class="bi bi-people-fill"></i>회원 관리
	</a>
	<a href="${pageContext.request.contextPath}/admin/goods.do" class="${adminTab eq 'goods' ? 'active' : ''}">
		<i class="bi bi-box-seam-fill"></i>등록 굿즈 관리
	</a>
</div>
