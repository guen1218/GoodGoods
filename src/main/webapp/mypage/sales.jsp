<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>판매 주문 관리 - GoodGoods</title>
<script>
	function submitSellerStatus(orderItemId) {
		const sel = document.getElementById('statusSel_' + orderItemId);
		const form = document.getElementById('sellerStatusForm');
		form.orderItemId.value = orderItemId;
		form.nextStatus.value = sel.value;
		form.submit();
	}

	function confirmSellerCancel(orderItemId) {
		if (!confirm('해당 주문을 판매 취소하시겠습니까?\n취소 시 상품의 판매 수량이 원래대로 복구됩니다.')) {
			return;
		}
		const form = document.getElementById('sellerCancelForm');
		form.orderItemId.value = orderItemId;
		form.submit();
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<jsp:include page="/include/mypageTabs.jsp" />

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">MY SHOP</div>
					<h2 class="h4 gg-section-title mb-0">내 판매 현황 및 발송 관리</h2>
				</div>
				<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-gg-primary btn-sm rounded-pill px-3">
					<i class="bi bi-plus-lg me-1"></i>새 굿즈 등록
				</a>
			</div>

			<!-- 개인 판매 요약 KPI 카드 (ORDER-004 사용자) -->
			<div class="row g-3 mb-4">
				<div class="col-md-6">
					<div class="gg-card p-4 d-flex align-items-center gap-3">
						<div class="gg-stat-icon" style="background:#eef2ff; color:#4f46e5;">
							<i class="bi bi-receipt-cutoff"></i>
						</div>
						<div>
							<div class="text-secondary small fw-semibold">총 판매 건수</div>
							<div class="fs-3 fw-bolder text-dark">${validSalesCount}<span class="fs-6 ms-1">건</span></div>
						</div>
					</div>
				</div>
				<div class="col-md-6">
					<div class="gg-card p-4 d-flex align-items-center gap-3">
						<div class="gg-stat-icon" style="background:#ecfdf5; color:#059669;">
							<i class="bi bi-cash-stack"></i>
						</div>
						<div>
							<div class="text-secondary small fw-semibold">총 판매 금액</div>
							<div class="fs-3 fw-bolder text-primary"><fmt:formatNumber value="${validSalesAmount}" pattern="#,###" /><span class="fs-6 ms-1">원</span></div>
						</div>
					</div>
				</div>
			</div>

			<c:choose>
				<c:when test="${not empty salesList}">
					<div class="gg-card overflow-hidden">
						<div class="table-responsive">
							<table class="table gg-table">
								<thead>
									<tr>
										<th>주문번호 / 일시</th>
										<th>판매 굿즈</th>
										<th>구매자 및 배송지</th>
										<th class="text-end">수량 / 결제액</th>
										<th class="text-center">현재 상태</th>
										<th class="text-center" style="min-width:190px;">배송 상태 갱신 / 취소</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="item" items="${salesList}">
										<tr>
											<td class="small">
												<strong class="text-dark">#${item.orderId}</strong>
												<div class="text-secondary"><c:out value="${item.orderDate}" /></div>
											</td>
											<td>
												<span class="gg-badge-main mb-1 d-inline-block"><c:out value="${item.mainTagName}" /></span>
												<div>
													<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}"
													   class="fw-bold text-dark">
														<c:out value="${item.goodsName}" />
													</a>
												</div>
											</td>
											<td class="small">
												<div><span class="text-secondary">구매자:</span> <strong><c:out value="${item.buyerNickname}" /></strong></div>
												<div><span class="text-secondary">수령인:</span> <c:out value="${item.receiverName}" /> (<c:out value="${item.receiverPhone}" />)</div>
												<div class="text-secondary"><c:out value="${item.deliveryAddress}" /></div>
												<c:if test="${not empty item.deliveryMemo}">
													<div class="text-primary fw-semibold"><i class="bi bi-chat-dots me-1"></i><c:out value="${item.deliveryMemo}" /></div>
												</c:if>
											</td>
											<td class="text-end">
												<div class="small text-secondary">${item.quantity}개</div>
												<strong class="text-primary"><fmt:formatNumber value="${item.subTotal}" pattern="#,###" />원</strong>
											</td>
											<td class="text-center">
												<span class="status-pill status-${item.itemStatus}">${item.statusLabel}</span>
											</td>
											<td class="text-center">
												<c:choose>
													<c:when test="${item.itemStatus eq 'CANCELLED'}">
														<span class="text-danger small fw-semibold">취소 완료</span>
													</c:when>
													<c:when test="${item.itemStatus eq 'DELIVERED'}">
														<span class="text-success small fw-bold"><i class="bi bi-check-all me-1"></i>배송 완료됨</span>
													</c:when>
													<c:otherwise>
														<div class="input-group input-group-sm mb-1">
															<select id="statusSel_${item.orderItemId}" class="form-select">
																<c:if test="${item.itemStatus eq 'PAID'}">
																	<option value="PAID" selected>결제완료</option>
																</c:if>
																<c:if test="${item.itemStatus eq 'PAID' or item.itemStatus eq 'PREPARING'}">
																	<option value="PREPARING" <c:if test="${item.itemStatus eq 'PREPARING'}">selected</c:if>>배송준비</option>
																</c:if>
																<option value="SHIPPING" <c:if test="${item.itemStatus eq 'SHIPPING'}">selected</c:if>>배송중</option>
																<option value="DELIVERED">배송완료</option>
															</select>
															<button type="button" class="btn btn-gg-primary" onclick="submitSellerStatus(${item.orderItemId})">변경</button>
														</div>
														<c:if test="${item.cancellable}">
															<button type="button" class="btn btn-outline-danger btn-sm w-100"
																	onclick="confirmSellerCancel(${item.orderItemId})">판매 취소</button>
														</c:if>
													</c:otherwise>
												</c:choose>
											</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>
						</div>
					</div>

					<form id="sellerStatusForm" action="${pageContext.request.contextPath}/order/statusUpdate.do" method="post" class="d-none">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="nextStatus" />
					</form>
					<form id="sellerCancelForm" action="${pageContext.request.contextPath}/order/cancel.do" method="post" class="d-none">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="returnUrl" value="/mypage/sales.do" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-inbox fs-1 text-secondary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">접수된 판매 주문 내역이 없습니다</h5>
						<p class="text-secondary small mb-3">나만의 굿즈를 등록하고 크리에이터 판매를 시작해보세요!</p>
						<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-gg-primary rounded-pill px-4">내 굿즈 등록하기</a>
					</div>
				</c:otherwise>
			</c:choose>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
