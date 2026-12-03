<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>전체 굿즈 관리 - GoodGoods</title>
<script>
	function changeGoodsStatus(goodsId, newStatus) {
		const msg = (newStatus === 'BLIND')
			? '해당 굿즈를 강제 판매 중지(BLIND) 처리하시겠습니까?\n일반 목록 및 검색 결과에서 즉시 숨김 처리됩니다.'
			: '해당 굿즈를 정상 판매(ON_SALE) 상태로 복구하시겠습니까?';
		if (!confirm(msg)) {
			return;
		}
		const form = document.getElementById('adminGoodsStatusForm');
		form.goodsId.value = goodsId;
		form.newStatus.value = newStatus;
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
			<jsp:include page="/include/adminTabs.jsp" />

			<div class="page-header">
				<h2>전체 등록 굿즈 조회 및 판매 중지(BLIND) 관리</h2>
				<span class="badge badge-soldout">ADMIN 전용</span>
			</div>

			<!-- 검색 필터 (GOODS-004) -->
			<div class="panel" style="padding:16px 20px;">
				<form action="${pageContext.request.contextPath}/admin/goods.do" method="get" style="display:flex; gap:10px; flex-wrap:wrap; align-items:center;">
					<select name="status" class="input-control" style="width:180px;">
						<option value="">전체 판매 상태</option>
						<option value="ON_SALE" <c:if test="${status eq 'ON_SALE'}">selected</c:if>>판매중 (ON_SALE)</option>
						<option value="BLIND" <c:if test="${status eq 'BLIND'}">selected</c:if>>관리자중지 (BLIND)</option>
						<option value="STOPPED" <c:if test="${status eq 'STOPPED'}">selected</c:if>>판매자중단 (STOPPED)</option>
					</select>
					<input type="text" name="keyword" class="input-control" style="max-width:340px;"
						   value="<c:out value='${keyword}' />" placeholder="상품명 또는 판매자 닉네임 검색" />
					<button type="submit" class="btn btn-primary btn-sm">검색</button>
					<a href="${pageContext.request.contextPath}/admin/goods.do" class="btn btn-outline btn-sm">초기화</a>
				</form>
			</div>

			<div class="panel" style="padding:0; overflow-x:auto;">
				<table class="data-table">
					<tr>
						<th width="7%">번호</th>
						<th>태그 / 상품명</th>
						<th width="15%">판매자</th>
						<th width="14%">가격 / 재고</th>
						<th width="12%">현재 상태</th>
						<th width="14%">등록일시</th>
						<th width="14%">블라인드 관리</th>
					</tr>
					<c:forEach var="g" items="${goodsList}">
						<tr>
							<td>#${g.goodsId}</td>
							<td style="text-align:left;">
								<div class="goods-tags" style="margin-bottom:4px;">
									<span class="badge badge-main"><c:out value="${g.mainTagName}" /></span>
									<c:forEach var="sub" items="${g.subTags}">
										<span class="badge badge-sub">#<c:out value="${sub.tagName}" /></span>
									</c:forEach>
								</div>
								<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${g.goodsId}" style="font-weight:700; color:#1f2937;">
									<c:out value="${g.goodsName}" />
								</a>
							</td>
							<td>
								<c:out value="${g.sellerNickname}" /><br />
								<span style="font-size:12px; color:#64748b;">(<c:out value="${g.sellerLoginId}" />)</span>
							</td>
							<td>
								<strong><fmt:formatNumber value="${g.price}" pattern="#,###" />원</strong><br />
								<span style="font-size:12px; color:#64748b;">재고 ${g.stock}개</span>
							</td>
							<td>
								<c:choose>
									<c:when test="${g.status eq 'ON_SALE'}">
										<span class="badge badge-active">ON_SALE</span>
									</c:when>
									<c:when test="${g.status eq 'BLIND'}">
										<span class="badge badge-soldout">BLIND</span>
									</c:when>
									<c:otherwise>
										<span class="badge badge-sub">STOPPED</span>
									</c:otherwise>
								</c:choose>
							</td>
							<td style="font-size:12px;"><c:out value="${g.regDate}" /></td>
							<td>
								<c:choose>
									<c:when test="${g.status eq 'BLIND'}">
										<button type="button" class="btn btn-primary btn-sm" onclick="changeGoodsStatus(${g.goodsId}, 'ON_SALE')">판매 복구</button>
									</c:when>
									<c:when test="${g.status eq 'ON_SALE'}">
										<button type="button" class="btn btn-danger btn-sm" onclick="changeGoodsStatus(${g.goodsId}, 'BLIND')">강제 판매중지</button>
									</c:when>
									<c:otherwise>
										<span style="font-size:12px; color:#94a3b8;">판매자 중단</span>
									</c:otherwise>
								</c:choose>
							</td>
						</tr>
					</c:forEach>
				</table>
			</div>

			<form id="adminGoodsStatusForm" action="${pageContext.request.contextPath}/admin/goodsStatus.do" method="post" style="display:none;">
				<input type="hidden" name="goodsId" />
				<input type="hidden" name="newStatus" />
			</form>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
