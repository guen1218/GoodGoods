package kr.ac.kopo.framework;

import java.util.HashMap;
import java.util.Map;

import kr.ac.kopo.controller.AdminDashboardController;
import kr.ac.kopo.controller.AdminEventListController;
import kr.ac.kopo.controller.AdminEventStatusController;
import kr.ac.kopo.controller.AdminEventWriteController;
import kr.ac.kopo.controller.AdminGoodsListController;
import kr.ac.kopo.controller.AdminGoodsStatusController;
import kr.ac.kopo.controller.AdminMemberListController;
import kr.ac.kopo.controller.AdminMemberStatusController;
import kr.ac.kopo.controller.AdminTagListController;
import kr.ac.kopo.controller.AdminTagSaveController;
import kr.ac.kopo.controller.BlockedTagFormController;
import kr.ac.kopo.controller.BlockedTagSaveController;
import kr.ac.kopo.controller.CartAddController;
import kr.ac.kopo.controller.CartDeleteController;
import kr.ac.kopo.controller.CartListController;
import kr.ac.kopo.controller.CartUpdateController;
import kr.ac.kopo.controller.CheckIdController;
import kr.ac.kopo.controller.Controller;
import kr.ac.kopo.controller.EventDetailController;
import kr.ac.kopo.controller.EventListController;
import kr.ac.kopo.controller.GoodsDeleteController;
import kr.ac.kopo.controller.GoodsDetailController;
import kr.ac.kopo.controller.GoodsEditController;
import kr.ac.kopo.controller.GoodsEditFormController;
import kr.ac.kopo.controller.GoodsListController;
import kr.ac.kopo.controller.GoodsWriteController;
import kr.ac.kopo.controller.GoodsWriteFormController;
import kr.ac.kopo.controller.JoinFormController;
import kr.ac.kopo.controller.JoinProcessController;
import kr.ac.kopo.controller.LoginController;
import kr.ac.kopo.controller.LoginProcessController;
import kr.ac.kopo.controller.LogoutController;
import kr.ac.kopo.controller.MainController;
import kr.ac.kopo.controller.MemberUpdateController;
import kr.ac.kopo.controller.MemberWithdrawController;
import kr.ac.kopo.controller.MyOrderListController;
import kr.ac.kopo.controller.MyPageInfoController;
import kr.ac.kopo.controller.MySalesListController;
import kr.ac.kopo.controller.OrderCancelController;
import kr.ac.kopo.controller.OrderCheckoutFormController;
import kr.ac.kopo.controller.OrderPlaceController;
import kr.ac.kopo.controller.OrderStatusUpdateController;
import kr.ac.kopo.controller.ReviewWriteController;
import kr.ac.kopo.controller.WishlistListController;
import kr.ac.kopo.controller.WishlistToggleController;

public class HandlerMapping {

	private Map<String, Controller> mappings;

	public HandlerMapping() {
		mappings = new HashMap<String, Controller>();

		// 1단계: 메인 페이지
		mappings.put("/main.do", new MainController());

		// 2단계: 회원/인증 (USER-001 ~ USER-003)
		mappings.put("/joinForm.do", new JoinFormController());
		mappings.put("/joinProcess.do", new JoinProcessController());
		mappings.put("/checkId.do", new CheckIdController());
		mappings.put("/login.do", new LoginController());
		mappings.put("/loginProcess.do", new LoginProcessController());
		mappings.put("/logout.do", new LogoutController());
		mappings.put("/mypage/info.do", new MyPageInfoController());
		mappings.put("/mypage/updateProcess.do", new MemberUpdateController());
		mappings.put("/mypage/withdraw.do", new MemberWithdrawController());

		// 2단계: 비선호 대표태그 차단 필터 (TAG-002 ~ TAG-003)
		mappings.put("/tag/blockForm.do", new BlockedTagFormController());
		mappings.put("/tag/blockSave.do", new BlockedTagSaveController());

		// 3단계: 굿즈 조회/검색/상세/등록/수정/삭제 및 위시리스트 (GOODS-001 ~ 003, GOODS-005)
		mappings.put("/goods/list.do", new GoodsListController());
		mappings.put("/goods/detail.do", new GoodsDetailController());
		mappings.put("/goods/writeForm.do", new GoodsWriteFormController());
		mappings.put("/goods/write.do", new GoodsWriteController());
		mappings.put("/goods/editForm.do", new GoodsEditFormController());
		mappings.put("/goods/edit.do", new GoodsEditController());
		mappings.put("/goods/delete.do", new GoodsDeleteController());
		mappings.put("/wishlist/toggle.do", new WishlistToggleController());
		mappings.put("/mypage/wishlist.do", new WishlistListController());

		// 4단계: 장바구니 및 주문/배송/취소 (CART-001, ORDER-001 ~ ORDER-003)
		mappings.put("/cart/list.do", new CartListController());
		mappings.put("/cart/add.do", new CartAddController());
		mappings.put("/cart/update.do", new CartUpdateController());
		mappings.put("/cart/delete.do", new CartDeleteController());
		mappings.put("/order/checkoutForm.do", new OrderCheckoutFormController());
		mappings.put("/order/place.do", new OrderPlaceController());
		mappings.put("/mypage/orders.do", new MyOrderListController());
		mappings.put("/mypage/sales.do", new MySalesListController());
		mappings.put("/order/statusUpdate.do", new OrderStatusUpdateController());
		mappings.put("/order/cancel.do", new OrderCancelController());

		// 5단계: 구매 확정 리뷰 및 관리자 페이지 (REV-001, ORDER-004, USER-004, TAG-001, GOODS-004)
		mappings.put("/review/write.do", new ReviewWriteController());
		mappings.put("/admin/dashboard.do", new AdminDashboardController());
		mappings.put("/admin/members.do", new AdminMemberListController());
		mappings.put("/admin/memberStatus.do", new AdminMemberStatusController());
		mappings.put("/admin/tags.do", new AdminTagListController());
		mappings.put("/admin/tagSave.do", new AdminTagSaveController());
		mappings.put("/admin/goods.do", new AdminGoodsListController());
		mappings.put("/admin/goodsStatus.do", new AdminGoodsStatusController());

		// 이벤트·기획전 조회 및 관리자 이벤트 관리 (EVENT-001 ~ EVENT-002)
		mappings.put("/event/list.do", new EventListController());
		mappings.put("/event/detail.do", new EventDetailController());
		mappings.put("/admin/events.do", new AdminEventListController());
		mappings.put("/admin/eventWrite.do", new AdminEventWriteController());
		mappings.put("/admin/eventStatus.do", new AdminEventStatusController());
	}

	public Controller getController(String uri) {
		return mappings.get(uri);
	}
}
