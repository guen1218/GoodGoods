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

	<section class="main-content">
		<div class="container">
			<div class="panel form-box" style="max-width:440px;">
				<div class="page-header">
					<h2>로그인</h2>
				</div>

				<form action="${pageContext.request.contextPath}/loginProcess.do" method="post">
					<div class="form-group">
						<label for="loginId">아이디</label>
						<input type="text" id="loginId" name="loginId" class="input-control" placeholder="아이디를 입력하세요" required autofocus />
					</div>

					<div class="form-group">
						<label for="password">비밀번호</label>
						<input type="password" id="password" name="password" class="input-control" placeholder="비밀번호를 입력하세요" required />
					</div>

					<button type="submit" class="btn btn-primary" style="width:100%; margin-top:8px;">로그인</button>
				</form>

				<div style="margin-top:20px; padding-top:16px; border-top:1px solid #eef2f6; text-align:center; font-size:13px; color:#64748b;">
					아직 GoodGoods 회원이 아니신가요?
					<a href="${pageContext.request.contextPath}/joinForm.do" style="color:#2b5c9e; font-weight:700; margin-left:6px;">회원가입 &rarr;</a>
				</div>
			</div>
		</div>
	</section>

	<footer>
		<jsp:include page="/include/footer.jsp" />
	</footer>
</body>
</html>
