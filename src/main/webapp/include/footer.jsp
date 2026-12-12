<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<div class="container">
	<div class="row g-3 align-items-center justify-content-between">
		<div class="col-md-8">
			<div class="d-flex align-items-center flex-wrap gap-2 mb-2">
				<span class="fw-bolder text-dark fs-6"><i class="bi bi-bag-heart-fill text-primary me-1"></i>GoodGoods</span>
				<span class="badge rounded-pill text-bg-light border text-secondary">취향 맞춤 크리에이터 굿즈 마켓</span>
			</div>
			<div class="d-flex flex-wrap gap-3 small mb-1">
				<a href="${pageContext.request.contextPath}/goods/list.do" class="text-secondary">전체 굿즈</a>
				<a href="${pageContext.request.contextPath}/event/list.do" class="text-secondary">이벤트·기획전</a>
				<span class="text-secondary">고객센터 평일 10:00 ~ 18:00 (주말·공휴일 휴무)</span>
			</div>
			<div class="text-secondary" style="font-size:0.8rem;">
				크리에이터와 팬덤을 잇는 안전한 굿즈 거래 공간 &middot; 전 상품 안전 결제 및 구매 확정 후기 지원
			</div>
		</div>
		<div class="col-md-4 text-md-end text-secondary small">
			Copyright &copy; 2026 <strong>GoodGoods</strong>. All Rights Reserved.
		</div>
	</div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
