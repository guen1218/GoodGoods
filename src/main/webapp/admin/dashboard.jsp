<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>관리자 통계 대시보드 - GoodGoods</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<jsp:include page="/include/adminTabs.jsp" />

			<div class="page-header">
				<h2>전체 주문 및 거래액 통계 대시보드</h2>
				<span class="badge badge-soldout">ADMIN 전용</span>
			</div>

			<!-- 전체 요약 카드 (ORDER-004 관리자) -->
			<div class="stat-grid">
				<div class="stat-card">
					<div class="stat-label">누적 유효 주문 건수 (취소 제외)</div>
					<div class="stat-value">${overallSummary.orderCount}건</div>
				</div>
				<div class="stat-card">
					<div class="stat-label">누적 전체 거래 금액 (취소 제외)</div>
					<div class="stat-value"><fmt:formatNumber value="${overallSummary.salesAmount}" pattern="#,###" />원</div>
				</div>
			</div>

			<div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(340px, 1fr)); gap:20px;">
				<!-- 1. 일별 전체 주문 건수 및 거래액 요약 -->
				<div class="panel">
					<h3 style="margin-top:0; color:#1f334d;">일별 주문 건수 및 거래액</h3>
					<c:choose>
						<c:when test="${not empty dailyStats}">
							<table class="data-table">
								<tr>
									<th>주문 일자</th>
									<th width="25%">주문 건수</th>
									<th width="38%">거래 금액</th>
								</tr>
								<c:forEach var="st" items="${dailyStats}">
									<tr>
										<td><strong><c:out value="${st.label}" /></strong></td>
										<td>${st.orderCount}건</td>
										<td style="text-align:right; font-weight:700; color:#2b5c9e;">
											<fmt:formatNumber value="${st.salesAmount}" pattern="#,###" />원
										</td>
									</tr>
								</c:forEach>
							</table>
						</c:when>
						<c:otherwise>
							<div class="empty-state" style="padding:28px;">집계된 주문 거래 내역이 없습니다.</div>
						</c:otherwise>
					</c:choose>
				</div>

				<!-- 2. 대표태그별 주문 건수 및 거래액 요약 -->
				<div class="panel">
					<h3 style="margin-top:0; color:#1f334d;">대표태그(장르)별 거래 요약</h3>
					<c:choose>
						<c:when test="${not empty tagStats}">
							<table class="data-table">
								<tr>
									<th>대표태그</th>
									<th width="25%">판매 항목 수</th>
									<th width="38%">거래 금액</th>
								</tr>
								<c:forEach var="st" items="${tagStats}">
									<tr>
										<td><span class="badge badge-main"><c:out value="${st.label}" /></span></td>
										<td>${st.orderCount}건</td>
										<td style="text-align:right; font-weight:700; color:#2b5c9e;">
											<fmt:formatNumber value="${st.salesAmount}" pattern="#,###" />원
										</td>
									</tr>
								</c:forEach>
							</table>
						</c:when>
						<c:otherwise>
							<div class="empty-state" style="padding:28px;">등록된 대표태그가 없습니다.</div>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
