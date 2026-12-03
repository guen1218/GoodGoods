<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>알림 - GoodGoods</title>
</head>
<body>
<div id="alertData"
     data-msg="<c:out value='${msg}' />"
     data-url="<c:out value='${url}' />"
     data-ctx="${pageContext.request.contextPath}"
     style="display:none;"></div>
<script>
	const el = document.getElementById('alertData');
	const msg = el.dataset.msg;
	const targetUrl = el.dataset.url;
	const ctx = el.dataset.ctx;
	if (msg) {
		alert(msg);
	}
	if (targetUrl === 'BACK') {
		history.back();
	} else if (targetUrl) {
		location.href = ctx + targetUrl;
	} else {
		location.href = ctx + '/main.do';
	}
</script>
</body>
</html>
