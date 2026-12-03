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
		if (confirm('이 굿즈를 삭제하시겠습니까?\n(주문 이력이 존재하는 상품은 거래 내역 보존을 위해 판매 중단 상태로 전환됩니다.)')) {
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
			<div style="margin-bottom:14px;">
				<a href="${pageContext.request.contextPath}/goods/list.do" style="color:#2b5c9e; font-weight:600; font-size:13px;">&larr; 굿즈 목록으로 돌아가기</a>
			</div>

			<c:if test="${goods.status ne 'ON_SALE'}">
				<div class="notice-bar" style="background-color:#fef2f2; border-color:#fecaca; color:#991b1b;">
					<span>현재 이 굿즈는 <strong><c:out value="${goods.status}" /></strong> 상태이므로 일반 목록 및 검색 결과에 노출되지 않습니다.</span>
				</div>
			</c:if>

			<!-- 상단 상품 요약 카드 (GOODS-002) -->
			<div class="panel detail-grid">
				<div class="detail-image-box">
					<c:choose>
						<c:when test="${not empty goods.imagePath}">
							<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="<c:out value='${goods.goodsName}' />" />
						</c:when>
						<c:otherwise>
							<span>NO IMAGE</span>
						</c:otherwise>
					</c:choose>
				</div>

				<div>
					<div class="goods-tags" style="margin-bottom:10px;">
						<span class="badge badge-main" style="font-size:13px; padding:4px 11px;"><c:out value="${goods.mainTagName}" /></span>
						<c:forEach var="sub" items="${goods.subTags}">
							<span class="badge badge-sub" style="font-size:13px; padding:4px 10px;">#<c:out value="${sub.tagName}" /></span>
						</c:forEach>
						<c:if test="${goods.stock le 0}">
							<span class="badge badge-soldout" style="font-size:13px; padding:4px 10px;">품절</span>
						</c:if>
					</div>

					<h2 style="margin:0 0 8px; font-size:24px; color:#1e293b;"><c:out value="${goods.goodsName}" /></h2>
					<div class="detail-price"><fmt:formatNumber value="${goods.price}" pattern="#,###" />원</div>

					<table class="detail-info-table">
						<tr>
							<th>판매자</th>
							<td><strong><c:out value="${goods.sellerNickname}" /></strong> (<c:out value="${goods.sellerLoginId}" />)</td>
						</tr>
						<tr>
							<th>잔여 재고</th>
							<td>
								<c:choose>
									<c:when test="${goods.stock gt 0}">
										<strong>${goods.stock}</strong>개 구매 가능
									</c:when>
									<c:otherwise>
										<span class="text-danger">일시 품절 (재고 0개)</span>
									</c:otherwise>
								</c:choose>
							</td>
						</tr>
						<tr>
							<th>평점 / 조회</th>
							<td>★ ${goods.avgRating} (리뷰 ${goods.reviewCount}건) &nbsp;|&nbsp; 조회수 ${goods.viewCnt} &nbsp;|&nbsp; 찜 ${goods.wishCount}</td>
						</tr>
						<tr>
							<th>등록일시</th>
							<td><c:out value="${goods.regDate}" /></td>
						</tr>
					</table>

					<!-- 본인 등록 여부에 따른 버튼 분기 (GOODS-002 핵심 요구사항) -->
					<c:choose>
						<c:when test="${not empty sessionScope.userVO and sessionScope.userVO.userId eq goods.sellerId}">
							<div style="background-color:#f8fafc; border:1px solid #dceaf8; border-radius:10px; padding:16px;">
								<div style="font-size:13px; color:#475569; margin-bottom:12px;">
									회원님이 직접 등록한 판매 굿즈입니다. 상품 정보를 수정하거나 삭제할 수 있습니다.
								</div>
								<div style="display:flex; gap:10px;">
									<a href="${pageContext.request.contextPath}/goods/editForm.do?goodsId=${goods.goodsId}" class="btn btn-primary" style="flex:1;">굿즈 수정</a>
									<button type="button" onclick="confirmDeleteGoods()" class="btn btn-danger" style="flex:1;">굿즈 삭제</button>
								</div>
								<form id="deleteGoodsForm" action="${pageContext.request.contextPath}/goods/delete.do" method="post" style="display:none;">
									<input type="hidden" name="goodsId" value="${goods.goodsId}" />
								</form>
							</div>
						</c:when>
						<c:otherwise>
							<form id="purchaseForm" method="post">
								<input type="hidden" name="mode" value="direct" />
								<input type="hidden" name="goodsId" value="${goods.goodsId}" />

								<c:if test="${goods.stock gt 0 and goods.status eq 'ON_SALE'}">
									<div style="display:flex; align-items:center; gap:12px; margin-bottom:16px;">
										<label for="buyQuantity" style="font-weight:700; color:#334155;">구매 수량</label>
										<input type="number" id="buyQuantity" name="quantity" class="input-control"
											   value="1" min="1" max="${goods.stock}" style="width:110px;" />
									</div>
								</c:if>

								<div style="display:flex; gap:10px; flex-wrap:wrap;">
									<c:choose>
										<c:when test="${goods.stock gt 0 and goods.status eq 'ON_SALE'}">
											<button type="button" onclick="submitAddCart()" class="btn btn-secondary" style="flex:1;">장바구니 담기</button>
											<button type="button" onclick="submitDirectOrder()" class="btn btn-primary" style="flex:1;">바로 구매</button>
										</c:when>
										<c:otherwise>
											<button type="button" class="btn btn-outline" style="flex:2; cursor:not-allowed;" disabled>현재 구매할 수 없는 상품입니다 (품절)</button>
										</c:otherwise>
									</c:choose>
								</div>
							</form>

							<form action="${pageContext.request.contextPath}/wishlist/toggle.do" method="post" style="margin-top:10px;">
								<input type="hidden" name="goodsId" value="${goods.goodsId}" />
								<input type="hidden" name="returnUrl" value="/goods/detail.do?goodsId=${goods.goodsId}" />
								<button type="submit" class="btn btn-outline" style="width:100%;">
									<c:choose>
										<c:when test="${isWished}">♥ 찜 해제 (${goods.wishCount})</c:when>
										<c:otherwise>♡ 관심 굿즈 찜하기 (${goods.wishCount})</c:otherwise>
									</c:choose>
								</button>
							</form>
						</c:otherwise>
					</c:choose>
				</div>
			</div>

			<!-- 상세 설명 영역 -->
			<div class="panel">
				<div class="page-header">
					<h2>상품 상세 설명</h2>
				</div>
				<div class="detail-desc-content"><c:out value="${goods.description}" /></div>
			</div>

			<!-- 구매 확정 후기 영역 (REV-001 연동 구조) -->
			<div class="panel">
				<div class="page-header">
					<h2>구매 확정 리뷰 (${goods.reviewCount})</h2>
					<span class="badge badge-main" style="font-size:14px;">평균 ★ ${goods.avgRating} / 5.0</span>
				</div>

				<c:choose>
					<c:when test="${not empty reviewList}">
						<table class="data-table">
							<tr>
								<th width="14%">별점</th>
								<th>후기 내용</th>
								<th width="16%">작성자</th>
								<th width="16%">작성일</th>
							</tr>
							<c:forEach var="rev" items="${reviewList}">
								<tr>
									<td style="color:#e69500; font-weight:700;">
										<c:forEach begin="1" end="${rev.rating}">★</c:forEach>
									</td>
									<td style="text-align:left;"><c:out value="${rev.content}" /></td>
									<td><c:out value="${rev.writerNickname}" /></td>
									<td><c:out value="${rev.regDate}" /></td>
								</tr>
							</c:forEach>
						</table>
					</c:when>
					<c:otherwise>
						<div class="empty-state" style="padding:28px;">
							아직 작성된 구매 확정 리뷰가 없습니다. 배송 완료 후 마이페이지 구매 내역에서 첫 리뷰를 남겨보세요!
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
