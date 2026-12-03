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
			alert('대표태그를 1개 선택해주세요.');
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
			<div class="panel form-box" style="max-width:740px;">
				<div class="page-header">
					<h2>굿즈 정보 수정</h2>
				</div>

				<form action="${pageContext.request.contextPath}/goods/edit.do" method="post"
					  enctype="multipart/form-data" onsubmit="return validateEditForm(this);">
					<input type="hidden" name="goodsId" value="${goods.goodsId}" />

					<div class="form-group">
						<label for="mainTagId">대표태그 (장르/컨셉 1개 필수) *</label>
						<select id="mainTagId" name="mainTagId" class="input-control" required>
							<option value="">-- 대표태그 선택 --</option>
							<c:forEach var="mTag" items="${mainTagList}">
								<option value="${mTag.mainTagId}" <c:if test="${goods.mainTagId eq mTag.mainTagId}">selected</c:if>>
									<c:out value="${mTag.tagName}" />
								</option>
							</c:forEach>
						</select>
					</div>

					<div class="form-group">
						<label>서브태그 (품목/속성 다중 선택 가능)</label>
						<div class="tag-check-list" style="padding:12px; border:1px solid #dceaf8; border-radius:8px; background-color:#f9fbfe;">
							<c:forEach var="sTag" items="${subTagList}">
								<label class="tag-chip-label">
									<input type="checkbox" name="subTagIds" value="${sTag.subTagId}"
										<c:if test="${not empty goods.subTagIds and goods.subTagIds.contains(sTag.subTagId)}">checked</c:if> />
									#<c:out value="${sTag.tagName}" />
								</label>
							</c:forEach>
						</div>
					</div>

					<div class="form-group">
						<label for="goodsName">상품명 *</label>
						<input type="text" id="goodsName" name="goodsName" class="input-control" maxlength="100"
							   value="<c:out value='${goods.goodsName}' />" required />
					</div>

					<div style="display:grid; grid-template-columns:1fr 1fr; gap:14px;">
						<div class="form-group">
							<label for="price">판매 가격 (원) *</label>
							<input type="number" id="price" name="price" class="input-control" min="0" max="99999999" value="${goods.price}" required />
						</div>
						<div class="form-group">
							<label for="stock">잔여 재고 수량 (개) *</label>
							<input type="number" id="stock" name="stock" class="input-control" min="0" max="99999" value="${goods.stock}" required />
						</div>
					</div>

					<div class="form-group">
						<label for="goodsImage">대표 이미지 변경 (미선택 시 기존 이미지 유지)</label>
						<c:if test="${not empty goods.imagePath}">
							<div style="display:flex; align-items:center; gap:14px; margin-bottom:8px; padding:10px; background:#f8fafc; border-radius:8px; border:1px solid #e2e8f0;">
								<img src="${pageContext.request.contextPath}${goods.imagePath}" alt="현재 이미지" style="width:64px; height:64px; object-fit:cover; border-radius:6px;" />
								<div>
									<div style="font-size:13px; color:#334155;">현재 파일: <c:out value="${empty goods.origImageName ? goods.imagePath : goods.origImageName}" /></div>
									<label style="font-size:12px; color:#b91c1c; font-weight:600; cursor:pointer; display:inline-flex; align-items:center; gap:4px; margin-top:4px;">
										<input type="checkbox" name="removeImage" value="Y" /> 기존 이미지 삭제
									</label>
								</div>
							</div>
						</c:if>
						<input type="file" id="goodsImage" name="goodsImage" class="input-control" accept=".jpg,.jpeg,.png,.webp" />
					</div>

					<div class="form-group">
						<label for="description">상품 상세 설명 *</label>
						<textarea id="description" name="description" class="input-control" rows="8" maxlength="2000" required><c:out value="${goods.description}" /></textarea>
					</div>

					<div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
						<a href="${pageContext.request.contextPath}/goods/detail.do?goodsId=${goods.goodsId}" class="btn btn-outline">취소</a>
						<button type="submit" class="btn btn-primary">수정 내용 저장</button>
					</div>
				</form>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
