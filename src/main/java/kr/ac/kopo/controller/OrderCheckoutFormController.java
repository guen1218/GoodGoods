package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cart.service.CartService;
import kr.ac.kopo.cart.service.CartServiceImpl;
import kr.ac.kopo.cart.vo.CartVO;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class OrderCheckoutFormController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		String mode = request.getParameter("mode");
		List<CartVO> checkoutItems = new ArrayList<>();
		int expectedTotal = 0;

		try {
			if ("direct".equals(mode)) {
				int goodsId = Integer.parseInt(request.getParameter("goodsId"));
				int quantity = Integer.parseInt(request.getParameter("quantity"));
				if (quantity < 1) {
					throw new IllegalArgumentException("구매 수량은 1개 이상이어야 합니다.");
				}

				GoodsService goodsService = new GoodsServiceImpl();
				GoodsVO goods = goodsService.getGoodsDetail(goodsId, false);
				if (goods == null || !"ON_SALE".equals(goods.getStatus())) {
					throw new IllegalArgumentException("현재 판매 중인 굿즈만 구매할 수 있습니다.");
				}
				if (goods.getSellerId() == sessionUser.getUserId()) {
					throw new IllegalArgumentException("본인이 등록한 굿즈는 구매할 수 없습니다.");
				}
				if (quantity > goods.getStock()) {
					throw new IllegalArgumentException("선택 수량이 현재 잔여 재고(" + goods.getStock() + "개)를 초과합니다.");
				}

				CartVO item = new CartVO();
				item.setGoodsId(goods.getGoodsId());
				item.setGoodsName(goods.getGoodsName());
				item.setMainTagName(goods.getMainTagName());
				item.setSellerId(goods.getSellerId());
				item.setSellerNickname(goods.getSellerNickname());
				item.setPrice(goods.getPrice());
				item.setStock(goods.getStock());
				item.setQuantity(quantity);
				item.setImagePath(goods.getImagePath());
				item.setGoodsStatus(goods.getStatus());
				checkoutItems.add(item);
				expectedTotal = item.getItemTotalPrice();

			} else if ("cart".equals(mode)) {
				String[] rawIds = request.getParameterValues("cartIds");
				List<Integer> cartIds = new ArrayList<>();
				if (rawIds != null) {
					for (String raw : rawIds) {
						cartIds.add(Integer.parseInt(raw.trim()));
					}
				}
				if (cartIds.isEmpty()) {
					throw new IllegalArgumentException("주문할 장바구니 상품을 선택해주세요.");
				}

				CartService cartService = new CartServiceImpl();
				checkoutItems = cartService.getSelectedCartItems(sessionUser.getUserId(), cartIds);
				if (checkoutItems.isEmpty()) {
					throw new IllegalArgumentException("선택한 장바구니 상품을 찾을 수 없습니다.");
				}

				for (CartVO item : checkoutItems) {
					if (item.getSellerId() == sessionUser.getUserId()) {
						throw new IllegalArgumentException("본인이 등록한 굿즈([" + item.getGoodsName() + "])는 구매할 수 없습니다.");
					}
					if (!"ON_SALE".equals(item.getGoodsStatus())) {
						throw new IllegalArgumentException("[" + item.getGoodsName() + "] 상품은 현재 판매 중지 상태입니다.");
					}
					if (item.getQuantity() > item.getStock()) {
						throw new IllegalArgumentException(
								"[" + item.getGoodsName() + "] 상품의 재고(" + item.getStock() + "개)가 부족합니다. 수량을 조정해주세요.");
					}
					expectedTotal += item.getItemTotalPrice();
				}
			} else {
				throw new IllegalArgumentException("올바르지 않은 주문 요청 경로입니다.");
			}

			MemberService memberService = new MemberServiceImpl();
			MemberVO buyer = memberService.getMemberById(sessionUser.getUserId());

			request.setAttribute("mode", mode);
			request.setAttribute("checkoutItems", checkoutItems);
			request.setAttribute("expectedTotal", expectedTotal);
			request.setAttribute("buyer", buyer);
			return "/order/checkoutForm.jsp";

		} catch (NumberFormatException e) {
			request.setAttribute("msg", "요청하신 상품 또는 수량 정보가 올바르지 않습니다.");
			request.setAttribute("url", "BACK");
			return "/common/alert.jsp";
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
			return "/common/alert.jsp";
		}
	}
}
