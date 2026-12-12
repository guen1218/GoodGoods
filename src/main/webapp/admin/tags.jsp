<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>태그 마스터 관리 - GoodGoods</title>
<script>
	function submitTagUpdate(tagType, tagId) {
		const nameInput = document.getElementById(tagType + 'Name_' + tagId);
		const useSel = document.getElementById(tagType + 'Use_' + tagId);
		if (!nameInput.value.trim()) {
			alert('태그명을 입력해주세요.');
			nameInput.focus();
			return;
		}
		document.getElementById('tmTagType').value = tagType;
		document.getElementById('tmMode').value = 'update';
		document.getElementById('tmTagId').value = tagId;
		document.getElementById('tmTagName').value = nameInput.value.trim();
		document.getElementById('tmUseYn').value = useSel.value;
		document.getElementById('tagManageForm').submit();
	}

	function submitTagDelete(tagType, tagId, goodsCount) {
		const msg = (goodsCount > 0)
			? '현재 ' + goodsCount + '개의 굿즈에서 사용 중인 카테고리입니다.\n삭제 대신 [숨김] 상태로 전환하여 신규 상품 등록 목록에서만 제외하시겠습니까?'
			: '사용 중인 굿즈가 없는 카테고리입니다. 완전히 삭제하시겠습니까?';
		if (!confirm(msg)) {
			return;
		}
		document.getElementById('tmTagType').value = tagType;
		document.getElementById('tmMode').value = 'delete';
		document.getElementById('tmTagId').value = tagId;
		document.getElementById('tagManageForm').submit();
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

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
				<div>
					<div class="text-primary fw-bold small">운영 관리 센터</div>
					<h2 class="h4 gg-section-title mb-0">장르 · 품목 카테고리 관리</h2>
				</div>
				<span class="badge rounded-pill text-bg-dark px-3 py-2"><i class="bi bi-shield-check text-warning me-1"></i>운영 관리 센터</span>
			</div>

			<div class="alert alert-warning border-0 rounded-4 d-flex align-items-center gap-2 small mb-4">
				<i class="bi bi-info-circle-fill fs-5"></i>
				<span>이미 등록된 굿즈에서 사용 중인 카테고리는 삭제 대신 <strong>미사용</strong>으로 전환할 수 있으며, 신규 등록 시 선택 목록에서만 제외됩니다.</span>
			</div>

			<div class="row g-4">
				<!-- 1. 장르 카테고리 관리 -->
				<div class="col-lg-6">
					<div class="gg-card p-4 h-100">
						<h3 class="h5 gg-section-title mb-3">
							<i class="bi bi-bookmark-star-fill text-primary me-2"></i>장르 카테고리
						</h3>

						<form action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" class="d-flex gap-2 mb-3">
							<input type="hidden" name="tagType" value="main" />
							<input type="hidden" name="mode" value="add" />
							<input type="text" name="tagName" class="form-control form-control-sm" maxlength="30"
								   placeholder="새 장르 이름 (예: 영화/드라마)" required />
							<select name="useYn" class="form-select form-select-sm" style="width:115px;">
								<option value="Y">사용중</option>
								<option value="N">미사용</option>
							</select>
							<button type="submit" class="btn btn-gg-primary btn-sm px-3 text-nowrap">+ 추가</button>
						</form>

						<div class="table-responsive">
							<table class="table gg-table">
								<thead>
									<tr>
										<th>번호</th>
										<th>장르 이름</th>
										<th class="text-center">등록 상품</th>
										<th>노출</th>
										<th class="text-end">관리</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="mTag" items="${mainTagList}">
										<tr>
											<td class="text-secondary small">#${mTag.mainTagId}</td>
											<td>
												<input type="text" id="mainName_${mTag.mainTagId}" class="form-control form-control-sm"
													   value="<c:out value='${mTag.tagName}' />" />
											</td>
											<td class="text-center small fw-semibold">${mTag.goodsCount}개</td>
											<td>
												<select id="mainUse_${mTag.mainTagId}" class="form-select form-select-sm">
													<option value="Y" <c:if test="${mTag.useYn eq 'Y'}">selected</c:if>>사용</option>
													<option value="N" <c:if test="${mTag.useYn eq 'N'}">selected</c:if>>숨김</option>
												</select>
											</td>
											<td class="text-end text-nowrap">
												<button type="button" class="btn btn-gg-soft btn-sm" onclick="submitTagUpdate('main', ${mTag.mainTagId})">저장</button>
												<button type="button" class="btn btn-light border btn-sm text-danger"
														onclick="submitTagDelete('main', ${mTag.mainTagId}, ${mTag.goodsCount})">삭제</button>
											</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>
						</div>
					</div>
				</div>

				<!-- 2. 품목 카테고리 관리 -->
				<div class="col-lg-6">
					<div class="gg-card p-4 h-100">
						<h3 class="h5 gg-section-title mb-3">
							<i class="bi bi-tags-fill text-primary me-2"></i>굿즈 품목 종류
						</h3>

						<form action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" class="d-flex gap-2 mb-3">
							<input type="hidden" name="tagType" value="sub" />
							<input type="hidden" name="mode" value="add" />
							<input type="text" name="tagName" class="form-control form-control-sm" maxlength="30"
								   placeholder="새 품목 이름 (예: 머그컵/텀블러)" required />
							<select name="useYn" class="form-select form-select-sm" style="width:115px;">
								<option value="Y">사용중</option>
								<option value="N">미사용</option>
							</select>
							<button type="submit" class="btn btn-gg-primary btn-sm px-3 text-nowrap">+ 추가</button>
						</form>

						<div class="table-responsive">
							<table class="table gg-table">
								<thead>
									<tr>
										<th>번호</th>
										<th>품목 이름</th>
										<th class="text-center">등록 상품</th>
										<th>노출</th>
										<th class="text-end">관리</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="sTag" items="${subTagList}">
										<tr>
											<td class="text-secondary small">#${sTag.subTagId}</td>
											<td>
												<input type="text" id="subName_${sTag.subTagId}" class="form-control form-control-sm"
													   value="<c:out value='${sTag.tagName}' />" />
											</td>
											<td class="text-center small fw-semibold">${sTag.goodsCount}개</td>
											<td>
												<select id="subUse_${sTag.subTagId}" class="form-select form-select-sm">
													<option value="Y" <c:if test="${sTag.useYn eq 'Y'}">selected</c:if>>사용</option>
													<option value="N" <c:if test="${sTag.useYn eq 'N'}">selected</c:if>>숨김</option>
												</select>
											</td>
											<td class="text-end text-nowrap">
												<button type="button" class="btn btn-gg-soft btn-sm" onclick="submitTagUpdate('sub', ${sTag.subTagId})">저장</button>
												<button type="button" class="btn btn-light border btn-sm text-danger"
														onclick="submitTagDelete('sub', ${sTag.subTagId}, ${sTag.goodsCount})">삭제</button>
											</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>
						</div>
					</div>
				</div>
			</div>

			<form id="tagManageForm" action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" class="d-none">
				<input type="hidden" id="tmTagType" name="tagType" />
				<input type="hidden" id="tmMode" name="mode" />
				<input type="hidden" id="tmTagId" name="tagId" />
				<input type="hidden" id="tmTagName" name="tagName" />
				<input type="hidden" id="tmUseYn" name="useYn" />
			</form>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
