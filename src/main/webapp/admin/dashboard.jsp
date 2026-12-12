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

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">운영 요약</div>
					<h2 class="h4 gg-section-title mb-0">주문 · 매출 현황</h2>
				</div>
				<span class="badge rounded-pill text-bg-dark px-3 py-2"><i class="bi bi-shield-check text-warning me-1"></i>운영 관리 센터</span>
			</div>

			<!-- 전체 요약 KPI 카드 -->
			<div class="row g-3 mb-4">
				<div class="col-md-6">
					<div class="gg-card p-4 d-flex align-items-center gap-3">
						<div class="gg-stat-icon" style="background:#eef2ff; color:#4f46e5;">
							<i class="bi bi-bag-check-fill"></i>
						</div>
						<div>
							<div class="text-secondary small fw-semibold">누적 유효 주문 건수 (취소 제외)</div>
							<div class="fs-2 fw-bolder text-dark">${overallSummary.orderCount}<span class="fs-6 ms-1">건</span></div>
						</div>
					</div>
				</div>
				<div class="col-md-6">
					<div class="gg-card p-4 d-flex align-items-center gap-3">
						<div class="gg-stat-icon" style="background:#fff1f2; color:#e11d48;">
							<i class="bi bi-graph-up-arrow"></i>
						</div>
						<div>
							<div class="text-secondary small fw-semibold">누적 전체 거래 금액 (취소 제외)</div>
							<div class="fs-2 fw-bolder text-primary">
								<fmt:formatNumber value="${overallSummary.salesAmount}" pattern="#,###" /><span class="fs-6 ms-1">원</span>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="row g-4">
				<!-- 1. 일별 주문 통계 -->
				<div class="col-lg-6">
					<div class="gg-card overflow-hidden h-100">
						<div class="px-4 py-3 bg-light border-bottom fw-bold">
							<i class="bi bi-calendar-week text-primary me-2"></i>일별 주문 건수 및 거래액
						</div>
						<c:choose>
							<c:when test="${not empty dailyStats}">
								<div class="table-responsive">
									<table class="table gg-table">
										<thead>
											<tr>
												<th>주문 일자</th>
												<th class="text-center">주문 건수</th>
												<th class="text-end">거래 금액</th>
											</tr>
										</thead>
										<tbody>
											<c:forEach var="st" items="${dailyStats}">
												<tr>
													<td class="fw-bold text-dark"><c:out value="${st.label}" /></td>
													<td class="text-center"><span class="badge rounded-pill text-bg-light border">${st.orderCount}건</span></td>
													<td class="text-end fw-bold text-primary">
														<fmt:formatNumber value="${st.salesAmount}" pattern="#,###" />원
													</td>
												</tr>
											</c:forEach>
										</tbody>
									</table>
								</div>
							</c:when>
							<c:otherwise>
								<div class="p-5 text-center text-secondary small">집계된 주문 거래 내역이 없습니다.</div>
							</c:otherwise>
						</c:choose>
					</div>
				</div>

				<!-- 2. 대표태그별 주문 통계 -->
				<div class="col-lg-6">
					<div class="gg-card overflow-hidden h-100">
						<div class="px-4 py-3 bg-light border-bottom fw-bold">
							<i class="bi bi-pie-chart-fill text-primary me-2"></i>장르별 거래 현황
						</div>
						<c:choose>
							<c:when test="${not empty tagStats}">
								<div class="table-responsive">
									<table class="table gg-table">
										<thead>
											<tr>
												<th>장르</th>
												<th class="text-center">판매 항목 수</th>
												<th class="text-end">거래 금액</th>
											</tr>
										</thead>
										<tbody>
											<c:forEach var="st" items="${tagStats}">
												<tr>
													<td><span class="gg-badge-main"><c:out value="${st.label}" /></span></td>
													<td class="text-center"><span class="badge rounded-pill text-bg-light border">${st.orderCount}건</span></td>
													<td class="text-end fw-bold text-primary">
														<fmt:formatNumber value="${st.salesAmount}" pattern="#,###" />원
													</td>
												</tr>
											</c:forEach>
										</tbody>
									</table>
								</div>
							</c:when>
							<c:otherwise>
								<div class="p-5 text-center text-secondary small">등록된 대표태그가 없습니다.</div>
							</c:otherwise>
						</c:choose>
					</div>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
