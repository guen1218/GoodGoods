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
			? '이미 ' + goodsCount + '개의 굿즈에 매핑된 태그입니다.\n물리 삭제 대신 비활성화(USE_YN = N)로 전환하여 신규 등록 목록에서 제외하시겠습니까?'
			: '매핑된 굿즈가 없는 태그입니다. 완전히 삭제하시겠습니까?';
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

			<div class="page-header">
				<h2>대표태그·서브태그 마스터 관리</h2>
				<span class="badge badge-soldout">ADMIN 전용</span>
			</div>

			<div class="notice-bar">
				<span>이미 굿즈에 매핑되어 사용 중인 태그는 데이터 무결성을 위해 물리 삭제가 제한되며, <strong>비활성(N)</strong> 처리 시 신규 굿즈 등록 및 필터 선택 목록에서만 제외됩니다.</span>
			</div>

			<div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(460px, 1fr)); gap:20px;">
				<!-- 1. 대표태그 관리 -->
				<div class="panel">
					<h3 style="margin-top:0; color:#1f334d;">대표태그 (핵심 컨셉/장르)</h3>
					<form action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" style="display:flex; gap:8px; margin-bottom:16px;">
						<input type="hidden" name="tagType" value="main" />
						<input type="hidden" name="mode" value="add" />
						<input type="text" name="tagName" class="input-control" maxlength="30" placeholder="신규 대표태그명 (예: 영화/드라마)" required />
						<select name="useYn" class="input-control" style="width:110px;">
							<option value="Y">사용(Y)</option>
							<option value="N">비활성(N)</option>
						</select>
						<button type="submit" class="btn btn-primary" style="white-space:nowrap;">+ 추가</button>
					</form>

					<table class="data-table">
						<tr>
							<th width="11%">ID</th>
							<th>대표태그명</th>
							<th width="16%">매핑수</th>
							<th width="20%">사용여부</th>
							<th width="24%">관리</th>
						</tr>
						<c:forEach var="mTag" items="${mainTagList}">
							<tr>
								<td>${mTag.mainTagId}</td>
								<td>
									<input type="text" id="mainName_${mTag.mainTagId}" class="input-control"
										   style="padding:5px 8px; font-size:13px;" value="<c:out value='${mTag.tagName}' />" />
								</td>
								<td>${mTag.goodsCount}건</td>
								<td>
									<select id="mainUse_${mTag.mainTagId}" class="input-control" style="padding:5px 6px; font-size:13px;">
										<option value="Y" <c:if test="${mTag.useYn eq 'Y'}">selected</c:if>>사용(Y)</option>
										<option value="N" <c:if test="${mTag.useYn eq 'N'}">selected</c:if>>비활성(N)</option>
									</select>
								</td>
								<td>
									<button type="button" class="btn btn-secondary btn-sm" onclick="submitTagUpdate('main', ${mTag.mainTagId})">저장</button>
									<button type="button" class="btn btn-outline btn-sm" onclick="submitTagDelete('main', ${mTag.mainTagId}, ${mTag.goodsCount})">삭제</button>
								</td>
							</tr>
						</c:forEach>
					</table>
				</div>

				<!-- 2. 서브태그 관리 -->
				<div class="panel">
					<h3 style="margin-top:0; color:#1f334d;">서브태그 (품목/속성)</h3>
					<form action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" style="display:flex; gap:8px; margin-bottom:16px;">
						<input type="hidden" name="tagType" value="sub" />
						<input type="hidden" name="mode" value="add" />
						<input type="text" name="tagName" class="input-control" maxlength="30" placeholder="신규 서브태그명 (예: 머그컵/텀블러)" required />
						<select name="useYn" class="input-control" style="width:110px;">
							<option value="Y">사용(Y)</option>
							<option value="N">비활성(N)</option>
						</select>
						<button type="submit" class="btn btn-primary" style="white-space:nowrap;">+ 추가</button>
					</form>

					<table class="data-table">
						<tr>
							<th width="11%">ID</th>
							<th>서브태그명</th>
							<th width="16%">매핑수</th>
							<th width="20%">사용여부</th>
							<th width="24%">관리</th>
						</tr>
						<c:forEach var="sTag" items="${subTagList}">
							<tr>
								<td>${sTag.subTagId}</td>
								<td>
									<input type="text" id="subName_${sTag.subTagId}" class="input-control"
										   style="padding:5px 8px; font-size:13px;" value="<c:out value='${sTag.tagName}' />" />
								</td>
								<td>${sTag.goodsCount}건</td>
								<td>
									<select id="subUse_${sTag.subTagId}" class="input-control" style="padding:5px 6px; font-size:13px;">
										<option value="Y" <c:if test="${sTag.useYn eq 'Y'}">selected</c:if>>사용(Y)</option>
										<option value="N" <c:if test="${sTag.useYn eq 'N'}">selected</c:if>>비활성(N)</option>
									</select>
								</td>
								<td>
									<button type="button" class="btn btn-secondary btn-sm" onclick="submitTagUpdate('sub', ${sTag.subTagId})">저장</button>
									<button type="button" class="btn btn-outline btn-sm" onclick="submitTagDelete('sub', ${sTag.subTagId}, ${sTag.goodsCount})">삭제</button>
								</td>
							</tr>
						</c:forEach>
					</table>
				</div>
			</div>

			<form id="tagManageForm" action="${pageContext.request.contextPath}/admin/tagSave.do" method="post" style="display:none;">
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
