<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>나의 구매 내역 - GoodGoods</title>
<script>
	function confirmBuyerCancel(orderItemId) {
		if (!confirm('선택한 주문을 취소하시겠습니까?\n배송 시작 전 주문은 즉시 취소 처리됩니다.')) {
			return;
		}
		const form = document.getElementById('buyerCancelForm');
		form.orderItemId.value = orderItemId;
		form.submit();
	}

	function toggleReviewBox(orderItemId) {
		const row = document.getElementById('reviewRow_' + orderItemId);
		if (row) {
			row.classList.toggle('d-none');
		}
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

			<div class="mb-4">
				<div class="text-primary fw-bold small">MY ORDERS</div>
				<h2 class="h4 gg-section-title mb-0">나의 구매 내역</h2>
			</div>

			<c:choose>
				<c:when test="${not empty orderList}">
					<c:forEach var="order" items="${orderList}">
						<div class="gg-card overflow-hidden mb-4">
							<div class="px-4 py-3 bg-light border-bottom d-flex justify-content-between align-items-center flex-wrap gap-2">
								<div class="d-flex align-items-center flex-wrap gap-2">
									<span class="badge rounded-pill text-bg-dark px-3 py-2">주문 #${order.orderId}</span>
									<span class="text-secondary small"><i class="bi bi-calendar3 me-1"></i><c:out value="${order.orderDate}" /></span>
									<c:if test="${order.orderStatus eq 'CANCELLED'}">
										<span class="status-pill status-CANCELLED">전체 취소됨</span>
									</c:if>
								</div>
								<div>
									<span class="text-secondary small me-1">총 결제 금액</span>
									<strong class="fs-5 fw-bolder text-primary">
										<fmt:formatNumber value="${order.activeTotalAmount}" pattern="#,###" />원
									</strong>
									<c:if test="${order.activeTotalAmount ne order.totalAmount}">
										<span class="text-secondary small ms-1">(최초 <fmt:formatNumber value="${order.totalAmount}" pattern="#,###" />원)</span>
									</c:if>
								</div>
							</div>

							<div class="px-4 py-2 border-bottom bg-white text-secondary small">
								<i class="bi bi-geo-alt-fill text-primary me-1"></i>
								<strong class="text-dark"><c:out value="${order.receiverName}" /></strong> (<c:out value="${order.receiverPhone}" />)
								&middot; <c:out value="${order.deliveryAddress}" />
								<c:if test="${not empty order.deliveryMemo}">
									<span class="text-primary ms-2">[메모: <c:out value="${order.deliveryMemo}" />]</span>
								</c:if>
							</div>

							<div class="table-responsive">
								<table class="table gg-table">
									<thead>
										<tr>
											<th>굿즈 상품</th>
											<th>판매자</th>
											<th class="text-end">결제 금액</th>
											<th class="text-center">배송 상태</th>
											<th class="text-center">취소 / 구매후기</th>
										</tr>
									</thead>
									<tbody>
										<c:forEach var="item" items="${order.items}">
											<tr>
												<td>
													<span class="gg-badge-main me-1"><c:out value="${item.mainTagName}" /></span>
													<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}"
													   class="fw-bold text-dark">
														<c:out value="${item.goodsName}" />
													</a>
												</td>
												<td class="text-secondary small"><c:out value="${item.sellerNickname}" /></td>
												<td class="text-end">
													<div class="small text-secondary"><fmt:formatNumber value="${item.unitPrice}" pattern="#,###" />원 &times; ${item.quantity}</div>
													<strong class="text-dark"><fmt:formatNumber value="${item.subTotal}" pattern="#,###" />원</strong>
												</td>
												<td class="text-center">
													<span class="status-pill status-${item.itemStatus}">${item.statusLabel}</span>
												</td>
												<td class="text-center">
													<c:choose>
														<c:when test="${item.cancellable}">
															<button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3"
																	onclick="confirmBuyerCancel(${item.orderItemId})">주문 취소</button>
														</c:when>
														<c:when test="${item.itemStatus eq 'DELIVERED'}">
															<c:choose>
																<c:when test="${item.reviewWritten}">
																	<span class="badge rounded-pill text-bg-light border text-secondary px-3 py-2">
																		<i class="bi bi-check2 me-1"></i>리뷰 완료
																	</span>
																</c:when>
																<c:otherwise>
																	<button type="button" class="btn btn-gg-soft btn-sm rounded-pill px-3"
																			onclick="toggleReviewBox(${item.orderItemId})">
																		<i class="bi bi-pencil-fill me-1"></i>리뷰 작성
																	</button>
																</c:otherwise>
															</c:choose>
														</c:when>
														<c:otherwise>
															<span class="text-secondary small">-</span>
														</c:otherwise>
													</c:choose>
												</td>
											</tr>

											<c:if test="${item.itemStatus eq 'DELIVERED' and not item.reviewWritten}">
												<tr id="reviewRow_${item.orderItemId}" class="d-none">
													<td colspan="5" class="bg-light p-3">
														<form action="${pageContext.request.contextPath}/review/write.do" method="post"
															  class="d-flex flex-wrap flex-md-nowrap gap-2 align-items-center">
															<input type="hidden" name="orderItemId" value="${item.orderItemId}" />
															<input type="hidden" name="goodsId" value="${item.goodsId}" />
															<select name="rating" class="form-select form-select-sm" style="width:155px;">
																<option value="5">★★★★★ (5점 최고)</option>
																<option value="4">★★★★☆ (4점 만족)</option>
																<option value="3">★★★☆☆ (3점 보통)</option>
																<option value="2">★★☆☆☆ (2점 아쉬움)</option>
																<option value="1">★☆☆☆☆ (1점 불만)</option>
															</select>
															<input type="text" name="content" class="form-control form-control-sm" maxlength="500"
																   placeholder="받아보신 굿즈는 어떠셨나요? 작가님께 따뜻한 후기를 남겨주세요" required />
															<button type="submit" class="btn btn-gg-primary btn-sm px-3 text-nowrap">후기 등록</button>
														</form>
													</td>
												</tr>
											</c:if>
										</c:forEach>
									</tbody>
								</table>
							</div>
						</div>
					</c:forEach>

					<form id="buyerCancelForm" action="${pageContext.request.contextPath}/order/cancel.do" method="post" class="d-none">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="returnUrl" value="/mypage/orders.do" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-bag-x fs-1 text-secondary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">아직 주문한 구매 내역이 없습니다</h5>
						<p class="text-secondary small mb-3">취향에 맞는 굿즈를 탐색하고 첫 주문을 시작해보세요.</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary rounded-pill px-4">굿즈 구경하기</a>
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
