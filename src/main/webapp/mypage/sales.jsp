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
		if (!confirm('판매자 권한으로 해당 주문 항목을 취소하시겠습니까?\n취소 즉시 상품 재고가 복구됩니다.')) {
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

			<div class="page-header">
				<h2>내 판매(접수 주문) 관리 및 현황</h2>
				<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-primary btn-sm">+ 새 굿즈 등록</a>
			</div>

			<!-- 개인 판매 요약 (ORDER-004 사용자 요약 연동) -->
			<div class="stat-grid">
				<div class="stat-card">
					<div class="stat-label">누적 유효 판매 건수 (취소 제외)</div>
					<div class="stat-value">${validSalesCount}건</div>
				</div>
				<div class="stat-card">
					<div class="stat-label">누적 총 판매 금액 (취소 제외)</div>
					<div class="stat-value"><fmt:formatNumber value="${validSalesAmount}" pattern="#,###" />원</div>
				</div>
			</div>

			<c:choose>
				<c:when test="${not empty salesList}">
					<div class="panel" style="padding:0; overflow-x:auto;">
						<table class="data-table">
							<tr>
								<th width="11%">주문번호/일시</th>
								<th width="22%">판매 굿즈</th>
								<th width="27%">구매자 / 배송지 정보</th>
								<th width="13%">수량 / 결제액</th>
								<th width="10%">현재 상태</th>
								<th width="17%">배송 상태 변경 / 취소</th>
							</tr>
							<c:forEach var="item" items="${salesList}">
								<tr>
									<td style="font-size:12px;">
										<strong>#${item.orderId}</strong><br />
										<span style="color:#64748b;"><c:out value="${item.orderDate}" /></span>
									</td>
									<td style="text-align:left;">
										<span class="badge badge-main"><c:out value="${item.mainTagName}" /></span>
										<div style="margin-top:4px;">
											<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}" style="font-weight:700; color:#1f2937;">
												<c:out value="${item.goodsName}" />
											</a>
										</div>
									</td>
									<td style="text-align:left; font-size:12px; line-height:1.5;">
										<div><strong>구매자:</strong> <c:out value="${item.buyerNickname}" /></div>
										<div><strong>수령인:</strong> <c:out value="${item.receiverName}" /> (<c:out value="${item.receiverPhone}" />)</div>
										<div><strong>주소:</strong> <c:out value="${item.deliveryAddress}" /></div>
										<c:if test="${not empty item.deliveryMemo}">
											<div style="color:#2b5c9e;"><strong>메모:</strong> <c:out value="${item.deliveryMemo}" /></div>
										</c:if>
									</td>
									<td>
										${item.quantity}개<br />
										<strong style="color:#2b5c9e;"><fmt:formatNumber value="${item.subTotal}" pattern="#,###" />원</strong>
									</td>
									<td>
										<span class="badge status-${item.itemStatus}">${item.statusLabel}</span>
									</td>
									<td>
										<c:choose>
											<c:when test="${item.itemStatus eq 'CANCELLED'}">
												<span style="font-size:12px; color:#b91c1c;">취소 완료</span>
											</c:when>
											<c:when test="${item.itemStatus eq 'DELIVERED'}">
												<span style="font-size:12px; color:#15803d; font-weight:600;">배송 완료됨</span>
											</c:when>
											<c:otherwise>
												<div style="display:flex; gap:4px; justify-content:center; margin-bottom:6px;">
													<select id="statusSel_${item.orderItemId}" class="input-control" style="padding:4px 6px; font-size:12px; width:100px;">
														<c:if test="${item.itemStatus eq 'PAID'}">
															<option value="PAID" selected>결제완료</option>
														</c:if>
														<c:if test="${item.itemStatus eq 'PAID' or item.itemStatus eq 'PREPARING'}">
															<option value="PREPARING" <c:if test="${item.itemStatus eq 'PREPARING'}">selected</c:if>>배송준비</option>
														</c:if>
														<option value="SHIPPING" <c:if test="${item.itemStatus eq 'SHIPPING'}">selected</c:if>>배송중</option>
														<option value="DELIVERED">배송완료</option>
													</select>
													<button type="button" class="btn btn-primary btn-sm" onclick="submitSellerStatus(${item.orderItemId})">변경</button>
												</div>
												<c:if test="${item.cancellable}">
													<button type="button" class="btn btn-danger btn-sm" style="width:100%;" onclick="confirmSellerCancel(${item.orderItemId})">판매 취소</button>
												</c:if>
											</c:otherwise>
										</c:choose>
									</td>
								</tr>
							</c:forEach>
						</table>
					</div>

					<form id="sellerStatusForm" action="${pageContext.request.contextPath}/order/statusUpdate.do" method="post" style="display:none;">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="nextStatus" />
					</form>
					<form id="sellerCancelForm" action="${pageContext.request.contextPath}/order/cancel.do" method="post" style="display:none;">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="returnUrl" value="/mypage/sales.do" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 12px; font-weight:700; color:#334155;">아직 접수된 판매 주문 내역이 없습니다.</p>
						<a href="${pageContext.request.contextPath}/goods/writeForm.do" class="btn btn-primary btn-sm">내 굿즈 등록하기</a>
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
