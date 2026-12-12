<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><c:out value="${goods.goodsName}" /> - GoodGoods</title>
<script>
	function stepDetailQty(delta) {
		const qtyInput = document.getElementById('buyQuantity');
		if (!qtyInput) return;
		const maxStock = parseInt(qtyInput.getAttribute('max'), 10);
		let val = parseInt(qtyInput.value || '1', 10) + delta;
		if (val < 1) val = 1;
		if (val > maxStock) val = maxStock;
		qtyInput.value = val;
	}

	function submitAddCart() {
		const qtyInput = document.getElementById('buyQuantity');
		const maxStock = parseInt(qtyInput.getAttribute('max'), 10);
		const qty = parseInt(qtyInput.value, 10);
		if (isNaN(qty) || qty < 1 || qty > maxStock) {
			alert('주문 수량은 1개 이상 ' + maxStock + '개 이하로 입력해주세요.');
			qtyInput.focus();
			return;
		}
		const form = document.getElementById('purchaseForm');
		form.action = '${pageContext.request.contextPath}/cart/add.do';
		form.method = 'post';
		form.submit();
	}

	function submitDirectOrder() {
		const qtyInput = document.getElementById('buyQuantity');
		const maxStock = parseInt(qtyInput.getAttribute('max'), 10);
		const qty = parseInt(qtyInput.value, 10);
		if (isNaN(qty) || qty < 1 || qty > maxStock) {
			alert('주문 수량은 1개 이상 ' + maxStock + '개 이하로 입력해주세요.');
			qtyInput.focus();
			return;
		}
		const form = document.getElementById('purchaseForm');
		form.action = '${pageContext.request.contextPath}/order/checkoutForm.do';
		form.method = 'post';
		form.submit();
	}

	function confirmDeleteGoods() {
		if (confirm('이 굿즈를 삭제하시겠습니까?\n이미 주문 내역이 있는 상품은 구매자 보호를 위해 판매 중단 상태로 전환됩니다.')) {
			document.getElementById('deleteGoodsForm').submit();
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
			<div class="mb-3">
				<a href="${pageContext.request.contextPath}/goods/list.do" class="text-secondary fw-semibold small text-decoration-none">
					<i class="bi bi-arrow-left me-1"></i>전체 굿즈 목록으로 돌아가기
				</a>
			</div>

			<c:if test="${goods.status ne 'ON_SALE'}">
				<div class="alert alert-danger border-0 rounded-4 d-flex align-items-center gap-2 mb-4">
					<i class="bi bi-exclamation-octagon-fill fs-5"></i>
					<span>현재 이 굿즈는 <strong>${goods.status eq 'BLIND' ? '운영정책에 따른 노출 제한' : '판매 종료'}</strong> 상태여서 일반 목록과 검색에는 노출되지 않습니다.</span>
				</div>
			</c:if>

			<!-- 상단 2단 상품 쇼케이스 (GOODS-002) -->
			<div class="gg-card p-4 p-lg-5 mb-4">
				<div class="row g-4 g-lg-5 align-items-start">
					<div class="col-lg-5">
						<div class="gg-detail-gallery position-relative">
							<c:choose>
								<c:when test="${not empty goods.imagePath}">
									<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="<c:out value='${goods.goodsName}' />" />
								</c:when>
								<c:otherwise>
									<i class="bi bi-gift display-3 opacity-50 mb-2" style="color:#6366f1;"></i>
									<span class="fw-bold">이미지 준비 중</span>
								</c:otherwise>
							</c:choose>
							<c:if test="${goods.stock le 0}">
								<div class="gg-soldout-overlay">
									<span class="gg-soldout-badge fs-6 px-4 py-2">품절</span>
								</div>
							</c:if>
						</div>
					</div>

					<div class="col-lg-7">
						<div class="d-flex flex-wrap gap-2 mb-3">
							<span class="gg-badge-main px-3 py-1" style="font-size:0.84rem;"><c:out value="${goods.mainTagName}" /></span>
							<c:forEach var="sub" items="${goods.subTags}">
								<span class="gg-badge-sub px-3 py-1" style="font-size:0.82rem;">#<c:out value="${sub.tagName}" /></span>
							</c:forEach>
							<c:if test="${goods.stock le 0}">
								<span class="gg-badge-coral px-3 py-1">품절</span>
							</c:if>
						</div>

						<h1 class="h3 fw-bolder text-dark mb-2"><c:out value="${goods.goodsName}" /></h1>

						<div class="d-flex align-items-baseline gap-2 mb-4 pb-3 border-bottom">
							<span class="display-6 fw-bolder" style="color:#4f46e5;">
								<fmt:formatNumber value="${goods.price}" pattern="#,###" />
							</span>
							<span class="fs-5 fw-bold text-dark">원</span>
						</div>

						<div class="row g-3 mb-4 small">
							<div class="col-sm-6">
								<div class="p-3 rounded-4 bg-light">
									<div class="text-secondary mb-1">크리에이터</div>
									<div class="fw-bold text-dark fs-6">
										<i class="bi bi-person-circle text-primary me-1"></i>
										<c:out value="${goods.sellerNickname}" />
									</div>
								</div>
							</div>
							<div class="col-sm-6">
								<div class="p-3 rounded-4 bg-light">
									<div class="text-secondary mb-1">남은 수량</div>
									<div class="fw-bold fs-6">
										<c:choose>
											<c:when test="${goods.stock gt 0}">
												<span class="text-success"><i class="bi bi-check-circle-fill me-1"></i>${goods.stock}개 구매 가능</span>
											</c:when>
											<c:otherwise>
												<span class="text-danger"><i class="bi bi-x-circle-fill me-1"></i>일시 품절</span>
											</c:otherwise>
										</c:choose>
									</div>
								</div>
							</div>
						</div>

						<div class="d-flex flex-wrap gap-3 text-secondary small mb-4">
							<span><i class="bi bi-star-fill text-warning me-1"></i>평점 <strong class="text-dark">${goods.avgRating}</strong> (${goods.reviewCount}개 리뷰)</span>
							<span>&middot;</span>
							<span><i class="bi bi-heart-fill text-danger me-1"></i>찜 <strong class="text-dark">${goods.wishCount}</strong></span>
							<span>&middot;</span>
							<span><i class="bi bi-eye me-1"></i>조회 <strong class="text-dark">${goods.viewCnt}</strong></span>
							<span>&middot;</span>
							<span><i class="bi bi-clock me-1"></i><c:out value="${goods.regDate}" /></span>
						</div>

						<!-- 본인 등록 상품 vs 구매자 액션 분기 (GOODS-002) -->
						<c:choose>
							<c:when test="${not empty sessionScope.userVO and sessionScope.userVO.userId eq goods.sellerId}">
								<div class="p-4 rounded-4 border" style="background-color:#f8fafc;">
									<div class="d-flex align-items-center gap-2 text-secondary small mb-3">
										<i class="bi bi-tools text-primary"></i>
										<span>회원님이 직접 등록한 판매 굿즈입니다. 정보를 수정하거나 판매를 관리할 수 있습니다.</span>
									</div>
									<div class="d-flex gap-2">
										<a href="${pageContext.request.contextPath}/goods/editForm.do?goodsId=${goods.goodsId}"
										   class="btn btn-gg-primary flex-fill py-2 rounded-3">
											<i class="bi bi-pencil-square me-1"></i>굿즈 정보 수정
										</a>
										<button type="button" onclick="confirmDeleteGoods()"
												class="btn btn-outline-danger flex-fill py-2 rounded-3 fw-semibold">
											<i class="bi bi-trash3 me-1"></i>굿즈 삭제
										</button>
									</div>
									<form id="deleteGoodsForm" action="${pageContext.request.contextPath}/goods/delete.do" method="post" class="d-none">
										<input type="hidden" name="goodsId" value="${goods.goodsId}" />
									</form>
								</div>
							</c:when>
							<c:otherwise>
								<form id="purchaseForm" method="post">
									<input type="hidden" name="mode" value="direct" />
									<input type="hidden" name="goodsId" value="${goods.goodsId}" />

									<c:if test="${goods.stock gt 0 and goods.status eq 'ON_SALE'}">
										<div class="d-flex align-items-center justify-content-between p-3 rounded-4 bg-light mb-3">
											<label for="buyQuantity" class="fw-bold text-dark mb-0">구매 수량 선택</label>
											<div class="input-group" style="width:145px;">
												<button type="button" class="btn btn-white border bg-white fw-bold" onclick="stepDetailQty(-1)">-</button>
												<input type="number" id="buyQuantity" name="quantity" class="form-control text-center fw-bold"
													   value="1" min="1" max="${goods.stock}" />
												<button type="button" class="btn btn-white border bg-white fw-bold" onclick="stepDetailQty(1)">+</button>
											</div>
										</div>
									</c:if>

									<div class="d-flex gap-2 mb-2">
										<c:choose>
											<c:when test="${goods.stock gt 0 and goods.status eq 'ON_SALE'}">
												<button type="button" onclick="submitAddCart()" class="btn btn-gg-soft flex-fill py-3 rounded-3 fs-6">
													<i class="bi bi-cart-plus me-1"></i>장바구니
												</button>
												<button type="button" onclick="submitDirectOrder()" class="btn btn-gg-primary flex-fill py-3 rounded-3 fs-6">
													<i class="bi bi-lightning-charge-fill me-1"></i>바로 구매하기
												</button>
											</c:when>
											<c:otherwise>
												<button type="button" class="btn btn-secondary w-100 py-3 rounded-3" disabled>
													현재 품절되어 구매할 수 없는 상품입니다
												</button>
											</c:otherwise>
										</c:choose>
									</div>
								</form>

								<form action="${pageContext.request.contextPath}/wishlist/toggle.do" method="post">
									<input type="hidden" name="goodsId" value="${goods.goodsId}" />
									<input type="hidden" name="returnUrl" value="/goods/detail.do?goodsId=${goods.goodsId}" />
									<button type="submit" class="btn ${isWished ? 'btn-gg-coral' : 'btn-gg-coral-outline'} w-100 py-2 rounded-3">
										<c:choose>
											<c:when test="${isWished}">
												<i class="bi bi-heart-fill me-1"></i>찜한 굿즈 해제 (${goods.wishCount})
											</c:when>
											<c:otherwise>
												<i class="bi bi-heart me-1"></i>관심 굿즈 찜하기 (${goods.wishCount})
											</c:otherwise>
										</c:choose>
									</button>
								</form>
							</c:otherwise>
						</c:choose>
					</div>
				</div>
			</div>

			<!-- 상세 설명 카드 -->
			<div class="gg-card p-4 p-lg-5 mb-4">
				<h3 class="h5 gg-section-title pb-3 mb-3 border-bottom">
					<i class="bi bi-file-earmark-richtext text-primary me-2"></i>상품 상세 설명
				</h3>
				<div class="gg-desc-pre"><c:out value="${goods.description}" /></div>
			</div>

			<!-- 구매 확정 후기 카드 (REV-001) -->
			<div class="gg-card p-4 p-lg-5">
				<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 pb-3 mb-4 border-bottom">
					<h3 class="h5 gg-section-title mb-0">
						<i class="bi bi-chat-heart-fill text-danger me-2"></i>구매자 후기
						<span class="text-primary ms-1">(${goods.reviewCount})</span>
					</h3>
					<span class="badge rounded-pill text-bg-warning px-3 py-2 fs-6">
						<i class="bi bi-star-fill me-1"></i>평균 ${goods.avgRating} / 5.0
					</span>
				</div>

				<c:choose>
					<c:when test="${not empty reviewList}">
						<div class="d-grid gap-3">
							<c:forEach var="rev" items="${reviewList}">
								<div class="p-3 rounded-4 border bg-light">
									<div class="d-flex justify-content-between align-items-center mb-2">
										<div class="d-flex align-items-center gap-2">
											<span class="text-warning">
												<c:forEach begin="1" end="${rev.rating}"><i class="bi bi-star-fill"></i></c:forEach>
											</span>
											<strong class="small text-dark"><c:out value="${rev.writerNickname}" /></strong>
											<span class="badge rounded-pill text-bg-light border text-secondary" style="font-size:0.7rem;">구매확정</span>
										</div>
										<span class="text-secondary small"><c:out value="${rev.regDate}" /></span>
									</div>
									<div class="text-dark small"><c:out value="${rev.content}" /></div>
								</div>
							</c:forEach>
						</div>
					</c:when>
					<c:otherwise>
						<div class="gg-empty-box py-4">
							<i class="bi bi-chat-square-quote fs-2 text-secondary opacity-50 d-block mb-2"></i>
							<div class="text-secondary small">아직 남겨진 구매 후기가 없어요. 굿즈를 받아보신 뒤 첫 번째 후기를 들려주세요!</div>
						</div>
					</c:otherwise>
				</c:choose>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
