<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>장바구니 - GoodGoods</title>
<script>
	function formatWon(num) {
		return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',') + '원';
	}

	function recalculateTotal() {
		const checkboxes = document.querySelectorAll('.cart-item-check');
		let selectedCount = 0;
		let totalAmount = 0;
		checkboxes.forEach(cb => {
			if (cb.checked) {
				selectedCount++;
				totalAmount += parseInt(cb.dataset.subtotal || '0', 10);
			}
		});
		const countEl = document.getElementById('selectedCountText');
		const subEl = document.getElementById('selectedSubTotalText');
		const totalEl = document.getElementById('selectedTotalText');
		if (countEl) countEl.textContent = selectedCount;
		if (subEl) subEl.textContent = formatWon(totalAmount);
		if (totalEl) totalEl.textContent = formatWon(totalAmount);
	}

	function toggleAllCart(masterCb) {
		document.querySelectorAll('.cart-item-check').forEach(cb => {
			cb.checked = masterCb.checked;
		});
		recalculateTotal();
	}

	function stepQty(cartId, delta, maxStock) {
		const input = document.getElementById('qty_' + cartId);
		let nextVal = parseInt(input.value || '1', 10) + delta;
		if (nextVal < 1) nextVal = 1;
		if (maxStock > 0 && nextVal > maxStock) {
			alert('잔여 재고(' + maxStock + '개)를 초과할 수 없습니다.');
			nextVal = maxStock;
		}
		input.value = nextVal;
	}

	function submitQtyUpdate(cartId, maxStock) {
		const input = document.getElementById('qty_' + cartId);
		const qty = parseInt(input.value, 10);
		if (isNaN(qty) || qty < 1) {
			alert('수량은 1개 이상 입력해주세요.');
			input.focus();
			return;
		}
		if (qty > maxStock) {
			alert('잔여 재고(' + maxStock + '개)를 초과할 수 없습니다.');
			input.value = maxStock;
			return;
		}
		const form = document.getElementById('qtyUpdateForm');
		form.cartId.value = cartId;
		form.quantity.value = qty;
		form.submit();
	}

	function submitSingleDelete(cartId) {
		if (!confirm('해당 상품을 장바구니에서 삭제하시겠습니까?')) {
			return;
		}
		const form = document.getElementById('singleDeleteForm');
		form.cartId.value = cartId;
		form.submit();
	}

	function submitSelectedDelete() {
		const checked = document.querySelectorAll('.cart-item-check:checked');
		if (checked.length === 0) {
			alert('삭제할 상품을 선택해주세요.');
			return;
		}
		if (!confirm('선택한 ' + checked.length + '개 상품을 장바구니에서 삭제하시겠습니까?')) {
			return;
		}
		const form = document.getElementById('cartActionForm');
		form.action = '${pageContext.request.contextPath}/cart/delete.do';
		form.submit();
	}

	function submitSelectedOrder() {
		const checked = document.querySelectorAll('.cart-item-check:checked');
		if (checked.length === 0) {
			alert('주문할 상품을 선택해주세요.');
			return;
		}
		for (const cb of checked) {
			if (cb.dataset.purchasable !== 'true') {
				alert('품절되었거나 재고 수량을 초과한 상품이 포함되어 있습니다.\n수량을 조정하거나 선택 해제 후 다시 시도해주세요.');
				return;
			}
		}
		const form = document.getElementById('cartActionForm');
		form.action = '${pageContext.request.contextPath}/order/checkoutForm.do';
		form.submit();
	}

	document.addEventListener('DOMContentLoaded', recalculateTotal);
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">SHOPPING CART</div>
					<h2 class="h3 gg-section-title mb-0">장바구니</h2>
				</div>
				<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-light border rounded-pill px-3 fw-semibold small">
					<i class="bi bi-arrow-left me-1"></i>쇼핑 계속하기
				</a>
			</div>

			<c:choose>
				<c:when test="${not empty cartList}">
					<form id="cartActionForm" method="post">
						<input type="hidden" name="mode" value="cart" />
						<div class="row g-4 align-items-start">
							<div class="col-lg-8">
								<div class="gg-card overflow-hidden">
									<div class="d-flex justify-content-between align-items-center px-4 py-3 bg-light border-bottom">
										<div class="form-check mb-0">
											<input class="form-check-input" type="checkbox" id="checkAllCart" checked onclick="toggleAllCart(this)" />
											<label class="form-check-label fw-bold small" for="checkAllCart">전체 상품 선택</label>
										</div>
										<button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3" onclick="submitSelectedDelete()">
											<i class="bi bi-trash3 me-1"></i>선택 삭제
										</button>
									</div>

									<div class="divide-y">
										<c:forEach var="item" items="${cartList}">
											<div class="p-4 border-bottom d-flex flex-column flex-md-row align-items-md-center justify-content-between gap-3">
												<div class="d-flex align-items-start gap-3">
													<div class="pt-1">
														<input type="checkbox" name="cartIds" value="${item.cartId}"
															   class="form-check-input cart-item-check"
															   data-subtotal="${item.itemTotalPrice}"
															   data-purchasable="${item.purchasable}"
															   <c:if test="${item.purchasable}">checked</c:if>
															   onchange="recalculateTotal()" />
													</div>

													<div class="rounded-3 border overflow-hidden flex-shrink-0 d-flex align-items-center justify-content-center bg-light"
														 style="width:74px; height:74px;">
														<c:choose>
															<c:when test="${not empty item.imagePath}">
																<img src="${pageContext.request.contextPath}${item.imagePath}" alt=""
																	 style="width:100%; height:100%; object-fit:cover;" />
															</c:when>
															<c:otherwise>
																<i class="bi bi-gift text-primary opacity-50 fs-4"></i>
															</c:otherwise>
														</c:choose>
													</div>

													<div>
														<div class="d-flex flex-wrap gap-1 mb-1">
															<span class="gg-badge-main"><c:out value="${item.mainTagName}" /></span>
															<c:if test="${not item.purchasable}">
																<span class="gg-badge-coral">
																	${item.goodsStatus ne 'ON_SALE' ? '판매중지' : (item.stock le 0 ? '품절' : '재고부족')}
																</span>
															</c:if>
														</div>
														<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}"
														   class="fw-bold text-dark d-block mb-1">
															<c:out value="${item.goodsName}" />
														</a>
														<div class="text-secondary small">
															판매자: <c:out value="${item.sellerNickname}" /> &middot;
															단가 <fmt:formatNumber value="${item.price}" pattern="#,###" />원
														</div>
													</div>
												</div>

												<div class="d-flex align-items-center justify-content-between justify-content-md-end gap-3 ps-4 ps-md-0">
													<div>
														<c:choose>
															<c:when test="${item.goodsStatus eq 'ON_SALE' and item.stock gt 0}">
																<div class="d-flex align-items-center gap-1">
																	<div class="input-group input-group-sm" style="width:112px;">
																		<button type="button" class="btn btn-light border" onclick="stepQty(${item.cartId}, -1, ${item.stock})">-</button>
																		<input type="number" id="qty_${item.cartId}" value="${item.quantity}" min="1" max="${item.stock}"
																			   class="form-control text-center fw-bold px-1" />
																		<button type="button" class="btn btn-light border" onclick="stepQty(${item.cartId}, 1, ${item.stock})">+</button>
																	</div>
																	<button type="button" class="btn btn-gg-soft btn-sm" onclick="submitQtyUpdate(${item.cartId}, ${item.stock})">변경</button>
																</div>
																<div class="text-secondary text-end mt-1" style="font-size:0.73rem;">잔여 재고 ${item.stock}개</div>
															</c:when>
															<c:otherwise>
																<span class="badge text-bg-secondary">구매 불가</span>
															</c:otherwise>
														</c:choose>
													</div>

													<div class="text-end" style="min-width:95px;">
														<div class="fw-bolder fs-6 text-primary">
															<fmt:formatNumber value="${item.itemTotalPrice}" pattern="#,###" />원
														</div>
													</div>

													<button type="button" class="btn btn-light border btn-sm text-secondary"
															onclick="submitSingleDelete(${item.cartId})" title="삭제">
														<i class="bi bi-x-lg"></i>
													</button>
												</div>
											</div>
										</c:forEach>
									</div>
								</div>
							</div>

							<!-- 우측 고정 결제 예정 요약 카드 -->
							<div class="col-lg-4">
								<div class="gg-card p-4 position-sticky" style="top:92px;">
									<h3 class="h5 gg-section-title pb-3 mb-3 border-bottom">결제 예정 금액</h3>

									<div class="d-flex justify-content-between text-secondary small mb-2">
										<span>선택 상품 수</span>
										<span><strong class="text-dark" id="selectedCountText">0</strong>건</span>
									</div>
									<div class="d-flex justify-content-between text-secondary small mb-2">
										<span>총 상품 금액</span>
										<span id="selectedSubTotalText" class="fw-semibold text-dark">0원</span>
									</div>
									<div class="d-flex justify-content-between text-secondary small pb-3 mb-3 border-bottom">
										<span>배송비</span>
										<span class="text-success fw-semibold">무료배송</span>
									</div>

									<div class="d-flex justify-content-between align-items-baseline mb-4">
										<span class="fw-bold text-dark">최종 결제 금액</span>
										<strong id="selectedTotalText" class="fs-3 fw-bolder text-primary">0원</strong>
									</div>

									<button type="button" class="btn btn-gg-primary w-100 py-3 rounded-3 fs-6" onclick="submitSelectedOrder()">
										<i class="bi bi-credit-card-2-front me-1"></i>선택 상품 주문하기
									</button>
								</div>
							</div>
						</div>
					</form>

					<form id="qtyUpdateForm" action="${pageContext.request.contextPath}/cart/update.do" method="post" class="d-none">
						<input type="hidden" name="cartId" />
						<input type="hidden" name="quantity" />
					</form>
					<form id="singleDeleteForm" action="${pageContext.request.contextPath}/cart/delete.do" method="post" class="d-none">
						<input type="hidden" name="cartId" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="gg-empty-box">
						<i class="bi bi-cart-x fs-1 text-secondary opacity-50 d-block mb-2"></i>
						<h5 class="fw-bold text-dark mb-1">장바구니에 담긴 굿즈가 없습니다</h5>
						<p class="text-secondary small mb-3">마음에 드는 크리에이터의 굿즈를 장바구니에 담아보세요!</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-gg-primary rounded-pill px-4">굿즈 둘러보기</a>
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
