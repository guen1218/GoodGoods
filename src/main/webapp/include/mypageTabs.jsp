<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="gg-subnav">
	<a href="${pageContext.request.contextPath}/mypage/orders.do" class="${activeTab eq 'orders' ? 'active' : ''}">
		<i class="bi bi-bag-check-fill"></i>구매 내역
	</a>
	<a href="${pageContext.request.contextPath}/mypage/sales.do" class="${activeTab eq 'sales' ? 'active' : ''}">
		<i class="bi bi-shop"></i>내 판매 관리
	</a>
	<a href="${pageContext.request.contextPath}/mypage/wishlist.do" class="${activeTab eq 'wishlist' ? 'active' : ''}">
		<i class="bi bi-heart-fill"></i>찜한 굿즈
	</a>
	<a href="${pageContext.request.contextPath}/mypage/info.do" class="${activeTab eq 'info' ? 'active' : ''}">
		<i class="bi bi-gear-fill"></i>유저 설정
	</a>
</div>
