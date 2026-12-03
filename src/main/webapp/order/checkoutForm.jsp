<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>주문/결제 - GoodGoods</title>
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
			<div class="page-header">
				<h2>주문서 작성 및 결제</h2>
			</div>

			<!-- 1. 주문 상품 내역 확인 -->
			<div class="panel">
				<h3 style="margin-top:0; color:#1f334d;">1. 주문 굿즈 내역</h3>
				<table class="data-table">
					<tr>
						<th>상품명</th>
						<th width="16%">판매자</th>
						<th width="15%">단가</th>
						<th width="10%">수량</th>
						<th width="18%">소계</th>
					</tr>
					<c:forEach var="item" items="${checkoutItems}">
						<tr>
							<td style="text-align:left;">
								<span class="badge badge-main"><c:out value="${item.mainTagName}" /></span>
								<strong style="margin-left:6px;"><c:out value="${item.goodsName}" /></strong>
							</td>
							<td><c:out value="${item.sellerNickname}" /></td>
							<td><fmt:formatNumber value="${item.price}" pattern="#,###" />원</td>
							<td>${item.quantity}개</td>
							<td style="font-weight:700; color:#2b5c9e;">
								<fmt:formatNumber value="${item.itemTotalPrice}" pattern="#,###" />원
							</td>
						</tr>
					</c:forEach>
				</table>
			</div>

			<!-- 2. 배송지 입력 및 결제 확정 폼 -->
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

				<div class="panel">
					<h3 style="margin-top:0; color:#1f334d;">2. 배송지 정보 입력</h3>
					<div style="display:grid; grid-template-columns:1fr 1fr; gap:14px;">
						<div class="form-group">
							<label for="receiverName">수령인 성함 *</label>
							<input type="text" id="receiverName" name="receiverName" class="input-control" maxlength="50"
								   value="<c:out value='${buyer.nickname}' />" required />
						</div>
						<div class="form-group">
							<label for="receiverPhone">수령인 연락처 *</label>
							<input type="text" id="receiverPhone" name="receiverPhone" class="input-control" maxlength="25"
								   value="<c:out value='${buyer.phone}' />" required />
						</div>
					</div>

					<div class="form-group">
						<label for="deliveryAddress">배송지 주소 *</label>
						<input type="text" id="deliveryAddress" name="deliveryAddress" class="input-control" maxlength="250"
							   value="<c:out value='${buyer.address}' />" required />
					</div>

					<div class="form-group">
						<label for="deliveryMemo">배송 요청 메모 (선택)</label>
						<input type="text" id="deliveryMemo" name="deliveryMemo" class="input-control" maxlength="150"
							   placeholder="예: 문 앞에 놓아주세요 / 파손 주의 부탁드립니다" />
					</div>
				</div>

				<div class="cart-summary-bar">
					<a href="javascript:history.back()" class="btn btn-outline">&larr; 이전으로</a>
					<div style="display:flex; align-items:center; gap:20px;">
						<div style="font-size:16px;">
							최종 결제 금액: <strong style="font-size:24px; color:#2b5c9e;"><fmt:formatNumber value="${expectedTotal}" pattern="#,###" />원</strong>
						</div>
						<button type="submit" class="btn btn-primary" style="padding:12px 24px; font-size:15px;">결제 및 주문 확정</button>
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
