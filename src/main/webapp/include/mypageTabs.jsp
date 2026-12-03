<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="sub-tabs">
	<a href="${pageContext.request.contextPath}/mypage/orders.do" class="${activeTab eq 'orders' ? 'active' : ''}">구매 내역</a>
	<a href="${pageContext.request.contextPath}/mypage/sales.do" class="${activeTab eq 'sales' ? 'active' : ''}">판매 주문 관리</a>
	<a href="${pageContext.request.contextPath}/mypage/wishlist.do" class="${activeTab eq 'wishlist' ? 'active' : ''}">찜한 굿즈</a>
	<a href="${pageContext.request.contextPath}/tag/blockForm.do" class="${activeTab eq 'blocked' ? 'active' : ''}">비선호 대표태그 설정</a>
	<a href="${pageContext.request.contextPath}/mypage/info.do" class="${activeTab eq 'info' ? 'active' : ''}">회원정보 수정·탈퇴</a>
</div>
