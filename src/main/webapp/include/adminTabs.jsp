<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="sub-tabs">
	<a href="${pageContext.request.contextPath}/admin/dashboard.do" class="${adminTab eq 'dashboard' ? 'active' : ''}">주문·매출 통계</a>
	<a href="${pageContext.request.contextPath}/admin/tags.do" class="${adminTab eq 'tags' ? 'active' : ''}">대표·서브태그 마스터 관리</a>
	<a href="${pageContext.request.contextPath}/admin/members.do" class="${adminTab eq 'members' ? 'active' : ''}">전체 회원 관리</a>
	<a href="${pageContext.request.contextPath}/admin/goods.do" class="${adminTab eq 'goods' ? 'active' : ''}">전체 굿즈·블라인드 관리</a>
</div>
