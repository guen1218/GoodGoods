<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>전체 굿즈·블라인드 관리 - GoodGoods</title>
<script>
	function changeGoodsStatus(goodsId, newStatus) {
		const msg = (newStatus === 'BLIND')
			? '해당 굿즈를 노출 제한 처리하시겠습니까?\n일반 목록과 검색 결과에서 즉시 숨김 처리됩니다.'
			: '해당 굿즈를 다시 정상 판매 상태로 복구하시겠습니까?';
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

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
				<div>
					<div class="text-primary fw-bold small">운영 관리 센터</div>
					<h2 class="h4 gg-section-title mb-0">전체 등록 굿즈 및 노출 제한 관리</h2>
				</div>
				<span class="badge rounded-pill text-bg-dark px-3 py-2"><i class="bi bi-shield-check text-warning me-1"></i>운영 관리 센터</span>
			</div>

			<div class="gg-card p-3 px-4 mb-4">
				<form action="${pageContext.request.contextPath}/admin/goods.do" method="get" class="row g-2 align-items-center">
					<div class="col-sm-3">
						<select name="status" class="form-select form-select-sm">
							<option value="">전체 판매 상태</option>
							<option value="ON_SALE" <c:if test="${status eq 'ON_SALE'}">selected</c:if>>판매중</option>
							<option value="BLIND" <c:if test="${status eq 'BLIND'}">selected</c:if>>운영자 노출제한</option>
							<option value="STOPPED" <c:if test="${status eq 'STOPPED'}">selected</c:if>>작가 판매종료</option>
						</select>
					</div>
					<div class="col-sm-6">
						<input type="text" name="keyword" class="form-control form-control-sm"
							   value="<c:out value='${keyword}' />" placeholder="상품명 또는 판매자 닉네임 검색" />
					</div>
					<div class="col-sm-3 d-flex gap-2">
						<button type="submit" class="btn btn-gg-primary btn-sm flex-fill"><i class="bi bi-search me-1"></i>검색</button>
						<a href="${pageContext.request.contextPath}/admin/goods.do" class="btn btn-light border btn-sm">초기화</a>
					</div>
				</form>
			</div>

			<div class="gg-card overflow-hidden">
				<div class="table-responsive">
					<table class="table gg-table">
						<thead>
							<tr>
								<th>번호</th>
								<th>태그 / 상품명</th>
								<th>판매자</th>
								<th class="text-end">가격 / 재고</th>
								<th class="text-center">현재 상태</th>
								<th>등록일시</th>
								<th class="text-center">블라인드 관리</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach var="g" items="${goodsList}">
								<tr>
									<td class="text-secondary small">#${g.goodsId}</td>
									<td>
										<div class="d-flex flex-wrap gap-1 mb-1">
											<span class="gg-badge-main"><c:out value="${g.mainTagName}" /></span>
											<c:forEach var="sub" items="${g.subTags}">
												<span class="gg-badge-sub">#<c:out value="${sub.tagName}" /></span>
											</c:forEach>
										</div>
										<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${g.goodsId}"
										   class="fw-bold text-dark">
											<c:out value="${g.goodsName}" />
										</a>
									</td>
									<td class="small">
										<strong class="text-dark"><c:out value="${g.sellerNickname}" /></strong>
										<div class="text-secondary">(<c:out value="${g.sellerLoginId}" />)</div>
									</td>
									<td class="text-end">
										<strong class="text-primary"><fmt:formatNumber value="${g.price}" pattern="#,###" />원</strong>
										<div class="text-secondary small">재고 ${g.stock}개</div>
									</td>
									<td class="text-center">
										<c:choose>
											<c:when test="${g.status eq 'ON_SALE'}">
												<span class="status-pill status-DELIVERED">판매중</span>
											</c:when>
											<c:when test="${g.status eq 'BLIND'}">
												<span class="status-pill status-CANCELLED">노출제한</span>
											</c:when>
											<c:otherwise>
												<span class="gg-badge-sub">판매종료</span>
											</c:otherwise>
										</c:choose>
									</td>
									<td class="text-secondary small"><c:out value="${g.regDate}" /></td>
									<td class="text-center">
										<c:choose>
											<c:when test="${g.status eq 'BLIND'}">
												<button type="button" class="btn btn-gg-primary btn-sm rounded-pill px-3"
														onclick="changeGoodsStatus(${g.goodsId}, 'ON_SALE')">판매 복구</button>
											</c:when>
											<c:when test="${g.status eq 'ON_SALE'}">
												<button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3"
														onclick="changeGoodsStatus(${g.goodsId}, 'BLIND')">강제 판매중지</button>
											</c:when>
											<c:otherwise>
												<span class="text-secondary small">판매자 중단</span>
											</c:otherwise>
										</c:choose>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</div>
			</div>

			<form id="adminGoodsStatusForm" action="${pageContext.request.contextPath}/admin/goodsStatus.do" method="post" class="d-none">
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
