<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>굿즈 정보 수정 - GoodGoods</title>
<script>
	function validateEditForm(form) {
		if (!form.mainTagId.value) {
			alert('굿즈 장르를 선택해주세요.');
			form.mainTagId.focus();
			return false;
		}
		const fileInput = form.goodsImage;
		if (fileInput && fileInput.files && fileInput.files.length > 0) {
			const file = fileInput.files[0];
			const ext = file.name.split('.').pop().toLowerCase();
			const allowed = ['jpg', 'jpeg', 'png', 'webp'];
			if (!allowed.includes(ext)) {
				alert('이미지는 jpg, jpeg, png, webp 형식만 업로드 가능합니다.');
				return false;
			}
			if (file.size > 10 * 1024 * 1024) {
				alert('이미지 파일 크기는 최대 10MB 이하만 가능합니다.');
				return false;
			}
		}
		return true;
	}
</script>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content">
		<div class="container">
			<div class="row justify-content-center">
				<div class="col-lg-8">
					<div class="gg-card p-4 p-md-5">
						<div class="d-flex justify-content-between align-items-center pb-3 mb-4 border-bottom">
							<div>
								<div class="text-primary fw-bold small">CREATOR STUDIO</div>
								<h2 class="h4 gg-section-title mb-0">굿즈 정보 수정</h2>
							</div>
							<span class="gg-badge-sub">상품번호 #${goods.goodsId}</span>
						</div>

						<form action="${pageContext.request.contextPath}/goods/edit.do" method="post"
							  enctype="multipart/form-data" onsubmit="return validateEditForm(this);">
							<input type="hidden" name="goodsId" value="${goods.goodsId}" />

							<div class="mb-4">
								<label for="mainTagId" class="form-label fw-bold small">굿즈 장르 <span class="text-danger">*</span></label>
								<select id="mainTagId" name="mainTagId" class="form-select" required>
									<option value="">-- 장르 선택 --</option>
									<c:forEach var="mTag" items="${mainTagList}">
										<option value="${mTag.mainTagId}" <c:if test="${goods.mainTagId eq mTag.mainTagId}">selected</c:if>>
											<c:out value="${mTag.tagName}" />
										</option>
									</c:forEach>
								</select>
							</div>

							<div class="mb-4">
								<label class="form-label fw-bold small d-block">굿즈 종류 (여러 개 선택 가능)</label>
								<div class="p-3 rounded-4 bg-light border d-flex flex-wrap gap-2">
									<c:forEach var="sTag" items="${subTagList}">
										<input type="checkbox" class="btn-check gg-chip-check"
											   name="subTagIds" id="edit_stag_${sTag.subTagId}" value="${sTag.subTagId}"
											   <c:if test="${not empty goods.subTagIds and goods.subTagIds.contains(sTag.subTagId)}">checked</c:if> />
										<label class="gg-chip-label" for="edit_stag_${sTag.subTagId}">
											#<c:out value="${sTag.tagName}" />
										</label>
									</c:forEach>
								</div>
							</div>

							<div class="mb-4">
								<label for="goodsName" class="form-label fw-bold small">굿즈 상품명 <span class="text-danger">*</span></label>
								<input type="text" id="goodsName" name="goodsName" class="form-control" maxlength="100"
									   value="<c:out value='${goods.goodsName}' />" required />
							</div>

							<div class="row g-3 mb-4">
								<div class="col-sm-6">
									<label for="price" class="form-label fw-bold small">판매 가격 <span class="text-danger">*</span></label>
									<div class="input-group">
										<input type="number" id="price" name="price" class="form-control" min="0" max="99999999" value="${goods.price}" required />
										<span class="input-group-text bg-light fw-semibold">원</span>
									</div>
								</div>
								<div class="col-sm-6">
									<label for="stock" class="form-label fw-bold small">잔여 재고 수량 <span class="text-danger">*</span></label>
									<div class="input-group">
										<input type="number" id="stock" name="stock" class="form-control" min="0" max="99999" value="${goods.stock}" required />
										<span class="input-group-text bg-light fw-semibold">개</span>
									</div>
								</div>
							</div>

							<div class="mb-4">
								<label for="goodsImage" class="form-label fw-bold small">대표 이미지 변경 (미첨부 시 기존 이미지 유지)</label>
								<c:if test="${not empty goods.imagePath}">
									<div class="d-flex align-items-center gap-3 p-3 mb-2 rounded-4 bg-light border">
										<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="현재 이미지"
											 class="rounded-3 border" style="width:72px; height:72px; object-fit:cover;" />
										<div>
											<div class="small fw-semibold text-dark mb-1">
												현재 파일: <c:out value="${empty goods.origImageName ? goods.imagePath : goods.origImageName}" />
											</div>
											<div class="form-check">
												<input class="form-check-input" type="checkbox" name="removeImage" value="Y" id="removeImgChk" />
												<label class="form-check-label small text-danger fw-semibold" for="removeImgChk">기존 이미지 삭제하기</label>
											</div>
										</div>
									</div>
								</c:if>
								<input type="file" id="goodsImage" name="goodsImage" class="form-control" accept=".jpg,.jpeg,.png,.webp" />
							</div>

							<div class="mb-4">
								<label for="description" class="form-label fw-bold small">상품 상세 설명 <span class="text-danger">*</span></label>
								<textarea id="description" name="description" class="form-control" rows="7" maxlength="2000" required><c:out value="${goods.description}" /></textarea>
							</div>

							<div class="d-flex justify-content-end gap-2 pt-3 border-top">
								<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}" class="btn btn-light border px-4">취소</a>
								<button type="submit" class="btn btn-gg-primary px-4">
									<i class="bi bi-save me-1"></i>수정 내용 저장
								</button>
							</div>
						</form>
					</div>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
