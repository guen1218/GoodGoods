<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>주문서 작성 및 결제 - GoodGoods</title>
<script>
	function confirmPlaceOrder() {
		return confirm('입력하신 배송지 정보로 주문 및 결제를 확정하시겠습니까?');
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="mb-4">
				<div class="text-primary fw-bold small">SECURE CHECKOUT</div>
				<h2 class="h3 gg-section-title mb-0">주문서 작성 및 결제</h2>
			</div>

			<form action="${pageContext.request.contextPath}/order/place.do" method="post" onsubmit="return confirmPlaceOrder();">
				<input type="hidden" name="mode" value="<c:out value='${mode}' />" />
				<c:choose>
					<c:when test="${mode eq 'direct'}">
						<input type="hidden" name="goodsId" value="${checkoutItems[0].goodsId}" />
						<input type="hidden" name="quantity" value="${checkoutItems[0].quantity}" />
					</c:when>
					<c:when test="${mode eq 'cart'}">
						<c:forEach var="item" items="${checkoutItems}">
							<input type="hidden" name="cartIds" value="${item.cartId}" />
						</c:forEach>
					</c:when>
				</c:choose>

				<div class="row g-4 align-items-start">
					<div class="col-lg-7">
						<!-- 1. 배송지 정보 카드 -->
						<div class="gg-card p-4 mb-4">
							<h3 class="h5 gg-section-title pb-3 mb-3 border-bottom">
								<i class="bi bi-truck text-primary me-2"></i>배송지 정보 입력
							</h3>

							<div class="row g-3 mb-3">
								<div class="col-sm-6">
									<label for="receiverName" class="form-label fw-semibold small">수령인 성함 <span class="text-danger">*</span></label>
									<input type="text" id="receiverName" name="receiverName" class="form-control" maxlength="50"
										   value="<c:out value='${buyer.nickname}' />" required />
								</div>
								<div class="col-sm-6">
									<label for="receiverPhone" class="form-label fw-semibold small">수령인 연락처 <span class="text-danger">*</span></label>
									<input type="text" id="receiverPhone" name="receiverPhone" class="form-control" maxlength="25"
										   value="<c:out value='${buyer.phone}' />" required />
								</div>
							</div>

							<div class="mb-3">
								<label for="deliveryAddress" class="form-label fw-semibold small">배송지 주소 <span class="text-danger">*</span></label>
								<input type="text" id="deliveryAddress" name="deliveryAddress" class="form-control" maxlength="250"
									   value="<c:out value='${buyer.address}' />" required />
							</div>

							<div>
								<label for="deliveryMemo" class="form-label fw-semibold small">배송 요청 메모 (선택)</label>
								<input type="text" id="deliveryMemo" name="deliveryMemo" class="form-control" maxlength="150"
									   placeholder="예: 문 앞에 놓아주세요 / 구김·파손 주의 부탁드립니다" />
							</div>
						</div>

						<!-- 2. 주문 상품 목록 카드 -->
						<div class="gg-card overflow-hidden">
							<div class="px-4 py-3 bg-light border-bottom fw-bold">
								<i class="bi bi-box2-heart text-primary me-2"></i>주문 굿즈 내역 (${fn:length(checkoutItems)}건)
							</div>
							<div class="table-responsive">
								<table class="table gg-table">
									<thead>
										<tr>
											<th>상품 정보</th>
											<th>판매자</th>
											<th class="text-end">단가 &times; 수량</th>
											<th class="text-end">합계</th>
										</tr>
									</thead>
									<tbody>
										<c:forEach var="item" items="${checkoutItems}">
											<tr>
												<td>
													<span class="gg-badge-main me-1"><c:out value="${item.mainTagName}" /></span>
													<strong class="text-dark"><c:out value="${item.goodsName}" /></strong>
												</td>
												<td class="text-secondary small"><c:out value="${item.sellerNickname}" /></td>
												<td class="text-end text-secondary small">
													<fmt:formatNumber value="${item.price}" pattern="#,###" />원 &times; ${item.quantity}개
												</td>
												<td class="text-end fw-bold text-primary">
													<fmt:formatNumber value="${item.itemTotalPrice}" pattern="#,###" />원
												</td>
											</tr>
										</c:forEach>
									</tbody>
								</table>
							</div>
						</div>
					</div>

					<!-- 우측 최종 결제 요약 카드 -->
					<div class="col-lg-5">
						<div class="gg-card p-4 position-sticky" style="top:92px;">
							<h3 class="h5 gg-section-title pb-3 mb-3 border-bottom">최종 결제 확인</h3>

							<div class="d-flex justify-content-between text-secondary small mb-2">
								<span>총 주문 상품</span>
								<span class="fw-semibold text-dark">${fn:length(checkoutItems)}종</span>
							</div>
							<div class="d-flex justify-content-between text-secondary small pb-3 mb-3 border-bottom">
								<span>배송비</span>
								<span class="text-success fw-semibold">무료</span>
							</div>

							<div class="d-flex justify-content-between align-items-baseline mb-3">
								<span class="fw-bold text-dark">총 결제 금액</span>
								<strong class="fs-2 fw-bolder text-primary">
									<fmt:formatNumber value="${expectedTotal}" pattern="#,###" /><span class="fs-6 ms-1">원</span>
								</strong>
							</div>

							<div class="p-3 rounded-3 bg-light text-secondary small mb-4">
								<i class="bi bi-shield-check text-primary me-1"></i>
								주문 완료와 동시에 수량이 안전하게 확보되며, 전 상품 무료배송 혜택이 적용됩니다.
							</div>

							<div class="d-grid gap-2">
								<button type="submit" class="btn btn-gg-primary py-3 rounded-3 fs-6">
									<i class="bi bi-lock-fill me-1"></i>결제 및 주문 확정하기
								</button>
								<a href="javascript:history.back()" class="btn btn-light border py-2 rounded-3 small fw-semibold">
									이전 화면으로 돌아가기
								</a>
							</div>
						</div>
					</div>
				</div>
			</form>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
