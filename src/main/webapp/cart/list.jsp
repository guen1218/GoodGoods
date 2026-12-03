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
		const totalEl = document.getElementById('selectedTotalText');
		if (countEl) countEl.textContent = selectedCount;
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
			<div class="page-header">
				<h2>장바구니</h2>
				<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-outline btn-sm">쇼핑 계속하기</a>
			</div>

			<c:choose>
				<c:when test="${not empty cartList}">
					<form id="cartActionForm" method="post">
						<input type="hidden" name="mode" value="cart" />
						<div class="panel" style="padding:0; overflow-x:auto;">
							<table class="data-table">
								<tr>
									<th width="5%">
										<input type="checkbox" checked onclick="toggleAllCart(this)" title="전체 선택" />
									</th>
									<th width="40%">상품 정보</th>
									<th width="14%">판매가</th>
									<th width="20%">수량 / 잔여재고</th>
									<th width="13%">합계 금액</th>
									<th width="8%">관리</th>
								</tr>
								<c:forEach var="item" items="${cartList}">
									<tr>
										<td>
											<input type="checkbox" name="cartIds" value="${item.cartId}"
												   class="cart-item-check"
												   data-subtotal="${item.itemTotalPrice}"
												   data-purchasable="${item.purchasable}"
												   <c:if test="${item.purchasable}">checked</c:if>
												   onchange="recalculateTotal()" />
										</td>
										<td style="text-align:left;">
											<div style="display:flex; align-items:center; gap:12px;">
												<div style="width:60px; height:60px; background:#eef4fb; border-radius:8px; overflow:hidden; flex-shrink:0; display:flex; align-items:center; justify-content:center; font-size:11px; color:#7b93b2;">
													<c:choose>
														<c:when test="${not empty item.imagePath}">
															<img src="${pageContext.request.contextPath}${item.imagePath}" alt="" style="width:100%; height:100%; object-fit:cover;" />
														</c:when>
														<c:otherwise>NO IMG</c:otherwise>
													</c:choose>
												</div>
												<div>
													<span class="badge badge-main" style="margin-bottom:4px;"><c:out value="${item.mainTagName}" /></span>
													<c:if test="${not item.purchasable}">
														<span class="badge badge-soldout">
															${item.goodsStatus ne 'ON_SALE' ? '판매중지' : (item.stock le 0 ? '품절' : '재고부족')}
														</span>
													</c:if>
													<div>
														<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}" style="font-weight:700; color:#1f2937;">
															<c:out value="${item.goodsName}" />
														</a>
													</div>
													<div style="font-size:12px; color:#64748b;">판매자: <c:out value="${item.sellerNickname}" /></div>
												</div>
											</div>
										</td>
										<td><fmt:formatNumber value="${item.price}" pattern="#,###" />원</td>
										<td>
											<c:choose>
												<c:when test="${item.goodsStatus eq 'ON_SALE' and item.stock gt 0}">
													<div style="display:inline-flex; align-items:center; gap:4px;">
														<button type="button" class="btn btn-outline btn-sm" onclick="stepQty(${item.cartId}, -1, ${item.stock})">-</button>
														<input type="number" id="qty_${item.cartId}" value="${item.quantity}" min="1" max="${item.stock}"
															   class="input-control" style="width:62px; padding:4px 6px; text-align:center;" />
														<button type="button" class="btn btn-outline btn-sm" onclick="stepQty(${item.cartId}, 1, ${item.stock})">+</button>
														<button type="button" class="btn btn-secondary btn-sm" onclick="submitQtyUpdate(${item.cartId}, ${item.stock})">변경</button>
													</div>
													<div style="font-size:11px; color:#64748b; margin-top:4px;">잔여 재고: ${item.stock}개</div>
												</c:when>
												<c:otherwise>
													<span class="text-danger" style="font-size:12px;">구매 불가</span>
												</c:otherwise>
											</c:choose>
										</td>
										<td style="font-weight:700; color:#2b5c9e;">
											<fmt:formatNumber value="${item.itemTotalPrice}" pattern="#,###" />원
										</td>
										<td>
											<button type="button" class="btn btn-outline btn-sm" onclick="submitSingleDelete(${item.cartId})">삭제</button>
										</td>
									</tr>
								</c:forEach>
							</table>
						</div>

						<div class="cart-summary-bar">
							<div style="display:flex; gap:8px; align-items:center;">
								<button type="button" class="btn btn-outline" onclick="submitSelectedDelete()">선택 상품 삭제</button>
							</div>
							<div style="display:flex; align-items:center; gap:20px; flex-wrap:wrap;">
								<div style="font-size:15px; color:#334155;">
									선택 상품 <strong id="selectedCountText">0</strong>건 &nbsp;|&nbsp;
									총 결제 예정 금액: <strong id="selectedTotalText" style="font-size:22px; color:#2b5c9e;">0원</strong>
								</div>
								<button type="button" class="btn btn-primary" onclick="submitSelectedOrder()">선택 상품 주문하기</button>
							</div>
						</div>
					</form>

					<!-- 중첩 form 방지를 위한 단일 수량변경·단건삭제 전송 폼 -->
					<form id="qtyUpdateForm" action="${pageContext.request.contextPath}/cart/update.do" method="post" style="display:none;">
						<input type="hidden" name="cartId" />
						<input type="hidden" name="quantity" />
					</form>
					<form id="singleDeleteForm" action="${pageContext.request.contextPath}/cart/delete.do" method="post" style="display:none;">
						<input type="hidden" name="cartId" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 12px; font-weight:700; color:#334155;">장바구니에 담긴 굿즈가 없습니다.</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-primary btn-sm">굿즈 보러 가기</a>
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
