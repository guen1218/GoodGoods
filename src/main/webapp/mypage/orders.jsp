<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>구매 내역 조회 - GoodGoods</title>
<script>
	function confirmBuyerCancel(orderItemId) {
		if (!confirm('선택한 주문 항목을 취소하시겠습니까?\n취소 즉시 결제취소(CANCELLED) 처리되며 상품 재고가 복구됩니다.')) {
			return;
		}
		const form = document.getElementById('buyerCancelForm');
		form.orderItemId.value = orderItemId;
		form.submit();
	}

	function toggleReviewBox(orderItemId) {
		const row = document.getElementById('reviewRow_' + orderItemId);
		if (row) {
			row.style.display = (row.style.display === 'none') ? 'table-row' : 'none';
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

			<div class="page-header">
				<h2>나의 구매 내역</h2>
			</div>

			<c:choose>
				<c:when test="${not empty orderList}">
					<c:forEach var="order" items="${orderList}">
						<div class="panel">
							<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; padding-bottom:12px; margin-bottom:12px; border-bottom:1px solid #dceaf8;">
								<div>
									<strong style="font-size:16px; color:#1f334d;">주문번호 #${order.orderId}</strong>
									<span style="color:#64748b; font-size:13px; margin-left:10px;">주문일시: <c:out value="${order.orderDate}" /></span>
									<c:if test="${order.orderStatus eq 'CANCELLED'}">
										<span class="badge status-CANCELLED" style="margin-left:6px;">전체 취소됨</span>
									</c:if>
								</div>
								<div style="font-size:14px;">
									유효 결제 금액:
									<strong style="color:#2b5c9e; font-size:17px;">
										<fmt:formatNumber value="${order.activeTotalAmount}" pattern="#,###" />원
									</strong>
									<c:if test="${order.activeTotalAmount ne order.totalAmount}">
										<span style="font-size:12px; color:#94a3b8;">(최초 주문액: <fmt:formatNumber value="${order.totalAmount}" pattern="#,###" />원)</span>
									</c:if>
								</div>
							</div>

							<div style="font-size:13px; color:#475569; margin-bottom:12px;">
								<strong>배송지:</strong>
								<c:out value="${order.receiverName}" /> (<c:out value="${order.receiverPhone}" />) |
								<c:out value="${order.deliveryAddress}" />
								<c:if test="${not empty order.deliveryMemo}">
									| 메모: <c:out value="${order.deliveryMemo}" />
								</c:if>
							</div>

							<table class="data-table">
								<tr>
									<th>굿즈 상품</th>
									<th width="14%">판매자</th>
									<th width="18%">단가 / 수량</th>
									<th width="14%">배송 상태</th>
									<th width="18%">주문취소 / 리뷰</th>
								</tr>
								<c:forEach var="item" items="${order.items}">
									<tr>
										<td style="text-align:left;">
											<span class="badge badge-main"><c:out value="${item.mainTagName}" /></span>
											<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${item.goodsId}" style="font-weight:700; margin-left:6px; color:#1f2937;">
												<c:out value="${item.goodsName}" />
											</a>
										</td>
										<td><c:out value="${item.sellerNickname}" /></td>
										<td>
											<fmt:formatNumber value="${item.unitPrice}" pattern="#,###" />원 &times; ${item.quantity}개<br />
											<strong style="color:#2b5c9e;"><fmt:formatNumber value="${item.subTotal}" pattern="#,###" />원</strong>
										</td>
										<td>
											<span class="badge status-${item.itemStatus}">${item.statusLabel}</span>
										</td>
										<td>
											<c:choose>
												<c:when test="${item.cancellable}">
													<button type="button" class="btn btn-danger btn-sm" onclick="confirmBuyerCancel(${item.orderItemId})">주문 취소</button>
												</c:when>
												<c:when test="${item.itemStatus eq 'DELIVERED'}">
													<c:choose>
														<c:when test="${item.reviewWritten}">
															<span class="badge badge-sub">리뷰 작성완료</span>
														</c:when>
														<c:otherwise>
															<button type="button" class="btn btn-secondary btn-sm" onclick="toggleReviewBox(${item.orderItemId})">리뷰 작성</button>
														</c:otherwise>
													</c:choose>
												</c:when>
												<c:otherwise>
													<span style="font-size:12px; color:#94a3b8;">-</span>
												</c:otherwise>
											</c:choose>
										</td>
									</tr>
									<c:if test="${item.itemStatus eq 'DELIVERED' and not item.reviewWritten}">
										<tr id="reviewRow_${item.orderItemId}" style="display:none;">
											<td colspan="5" style="background-color:#f8fbff; text-align:left; padding:14px;">
												<form action="${pageContext.request.contextPath}/review/write.do" method="post" style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
													<input type="hidden" name="orderItemId" value="${item.orderItemId}" />
													<input type="hidden" name="goodsId" value="${item.goodsId}" />
													<select name="rating" class="input-control" style="width:130px;">
														<option value="5">★★★★★ (5점)</option>
														<option value="4">★★★★☆ (4점)</option>
														<option value="3">★★★☆☆ (3점)</option>
														<option value="2">★★☆☆☆ (2점)</option>
														<option value="1">★☆☆☆☆ (1점)</option>
													</select>
													<input type="text" name="content" class="input-control" style="flex:1; min-width:220px;" maxlength="500"
														   placeholder="구매 확정 후기를 입력해주세요 (주문 항목당 1회 작성 가능)" required />
													<button type="submit" class="btn btn-primary btn-sm">리뷰 등록</button>
												</form>
											</td>
										</tr>
									</c:if>
								</c:forEach>
							</table>
						</div>
					</c:forEach>

					<form id="buyerCancelForm" action="${pageContext.request.contextPath}/order/cancel.do" method="post" style="display:none;">
						<input type="hidden" name="orderItemId" />
						<input type="hidden" name="returnUrl" value="/mypage/orders.do" />
					</form>
				</c:when>
				<c:otherwise>
					<div class="empty-state">
						<p style="margin:0 0 12px; font-weight:700; color:#334155;">아직 주문한 구매 내역이 없습니다.</p>
						<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-primary btn-sm">굿즈 구경하러 가기</a>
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
