<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>새 굿즈 판매 등록 - GoodGoods</title>
<script>
	function validateGoodsForm(form) {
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
								<h2 class="h4 gg-section-title mb-0">새 굿즈 판매 등록</h2>
							</div>
							<span class="gg-badge-main"><i class="bi bi-magic me-1"></i>즉시 판매 오픈</span>
						</div>

						<form action="${pageContext.request.contextPath}/goods/write.do" method="post"
							  enctype="multipart/form-data" onsubmit="return validateGoodsForm(this);">

							<div class="mb-4">
								<label for="mainTagId" class="form-label fw-bold small">굿즈 장르 <span class="text-danger">*</span></label>
								<select id="mainTagId" name="mainTagId" class="form-select" required>
									<option value="">-- 어떤 장르의 굿즈인가요? --</option>
									<c:forEach var="mTag" items="${mainTagList}">
										<option value="${mTag.mainTagId}"><c:out value="${mTag.tagName}" /></option>
									</c:forEach>
								</select>
							</div>

							<div class="mb-4">
								<label class="form-label fw-bold small d-block">굿즈 종류 (해당하는 품목을 모두 골라주세요)</label>
								<div class="p-3 rounded-4 bg-light border d-flex flex-wrap gap-2">
									<c:forEach var="sTag" items="${subTagList}">
										<input type="checkbox" class="btn-check gg-chip-check"
											   name="subTagIds" id="write_stag_${sTag.subTagId}" value="${sTag.subTagId}" />
										<label class="gg-chip-label" for="write_stag_${sTag.subTagId}">
											#<c:out value="${sTag.tagName}" />
										</label>
									</c:forEach>
								</div>
							</div>

							<div class="mb-4">
								<label for="goodsName" class="form-label fw-bold small">굿즈 상품명 <span class="text-danger">*</span></label>
								<input type="text" id="goodsName" name="goodsName" class="form-control" maxlength="100"
									   placeholder="구매자의 눈길을 사로잡을 상품명을 입력하세요" required />
							</div>

							<div class="row g-3 mb-4">
								<div class="col-sm-6">
									<label for="price" class="form-label fw-bold small">판매 가격 <span class="text-danger">*</span></label>
									<div class="input-group">
										<input type="number" id="price" name="price" class="form-control" min="0" max="99999999" value="10000" required />
										<span class="input-group-text bg-light fw-semibold">원</span>
									</div>
								</div>
								<div class="col-sm-6">
									<label for="stock" class="form-label fw-bold small">초기 재고 수량 <span class="text-danger">*</span></label>
									<div class="input-group">
										<input type="number" id="stock" name="stock" class="form-control" min="0" max="99999" value="10" required />
										<span class="input-group-text bg-light fw-semibold">개</span>
									</div>
								</div>
							</div>

							<div class="mb-4">
								<label for="goodsImage" class="form-label fw-bold small">상품 대표 사진</label>
								<input type="file" id="goodsImage" name="goodsImage" class="form-control" accept=".jpg,.jpeg,.png,.webp" />
								<div class="form-text">JPG, PNG, WEBP 형식의 사진을 최대 10MB까지 올릴 수 있어요.</div>
							</div>

							<div class="mb-4">
								<label for="description" class="form-label fw-bold small">상품 상세 설명 <span class="text-danger">*</span></label>
								<textarea id="description" name="description" class="form-control" rows="7" maxlength="2000"
										  placeholder="굿즈 사이즈, 소재, 특전 구성, 배송 유의사항 등을 자세히 작성해주세요." required></textarea>
							</div>

							<div class="d-flex justify-content-end gap-2 pt-3 border-top">
								<a href="${pageContext.request.contextPath}/goods/list.do" class="btn btn-light border px-4">취소</a>
								<button type="submit" class="btn btn-gg-primary px-4">
									<i class="bi bi-check2-circle me-1"></i>굿즈 등록하기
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
