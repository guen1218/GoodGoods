<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>로그인 - GoodGoods</title>
</head>
<body>
	<header>
		<jsp:include page="/include/topMenu.jsp" />
	</header>

	<section class="main-content d-flex align-items-center">
		<div class="container">
			<div class="row justify-content-center">
				<div class="col-md-7 col-lg-5" style="max-width:460px;">
					<div class="gg-card p-4 p-sm-5">
						<div class="text-center mb-4">
							<div class="gg-brand-icon mx-auto mb-3" style="width:52px; height:52px; font-size:1.5rem; border-radius:16px;">
								<i class="bi bi-bag-heart-fill"></i>
							</div>
							<h2 class="h4 gg-section-title mb-1">GoodGoods 로그인</h2>
							<p class="text-secondary small mb-0">내 취향 맞춤 굿즈 쇼핑과 판매를 시작하세요</p>
						</div>

						<form action="${pageContext.request.contextPath}/loginProcess.do" method="post">
							<div class="mb-3">
								<label for="loginId" class="form-label fw-semibold small">아이디</label>
								<div class="input-group">
									<span class="input-group-text bg-light border-end-0 text-secondary"><i class="bi bi-person"></i></span>
									<input type="text" id="loginId" name="loginId" class="form-control border-start-0 ps-0"
										   placeholder="아이디를 입력하세요" required autofocus />
								</div>
							</div>

							<div class="mb-4">
								<label for="password" class="form-label fw-semibold small">비밀번호</label>
								<div class="input-group">
									<span class="input-group-text bg-light border-end-0 text-secondary"><i class="bi bi-lock"></i></span>
									<input type="password" id="password" name="password" class="form-control border-start-0 ps-0"
										   placeholder="비밀번호를 입력하세요" required />
								</div>
							</div>

							<button type="submit" class="btn btn-gg-primary w-100 py-2 rounded-3 fs-6">
								로그인하기 <i class="bi bi-arrow-right-short"></i>
							</button>
						</form>

						<div class="mt-4 pt-3 border-top text-center small text-secondary">
							아직 GoodGoods 회원이 아니신가요?
							<a href="${pageContext.request.contextPath}/joinForm.do" class="fw-bold text-primary ms-1">회원가입 &rarr;</a>
						</div>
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
