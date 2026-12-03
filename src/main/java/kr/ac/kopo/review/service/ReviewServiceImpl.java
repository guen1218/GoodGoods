package kr.ac.kopo.review.service;

import java.util.List;

import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.review.dao.ReviewDAO;
import kr.ac.kopo.review.dao.ReviewDAOImpl;
import kr.ac.kopo.review.vo.ReviewVO;

public class ReviewServiceImpl implements ReviewService {

	private final ReviewDAO reviewDao;

	public ReviewServiceImpl() {
		this.reviewDao = new ReviewDAOImpl();
	}

	@Override
	public int writeReview(int writerUserId, int orderItemId, int rating, String content) throws Exception {
		if (rating < 1 || rating > 5) {
			throw new IllegalArgumentException("별점은 1점부터 5점 사이로 선택해주세요.");
		}
		String trimmedContent = (content == null) ? "" : content.trim();
		if (trimmedContent.isEmpty() || trimmedContent.length() > 500) {
			throw new IllegalArgumentException("후기 내용은 1~500자 이내로 입력해주세요.");
		}

		OrderItemVO orderItem = reviewDao.findOrderItemForReview(orderItemId);
		if (orderItem == null) {
			throw new IllegalArgumentException("존재하지 않는 주문 항목입니다.");
		}
		if (orderItem.getBuyerId() != writerUserId) {
			throw new SecurityException("본인이 구매한 주문 항목에만 리뷰를 작성할 수 있습니다.");
		}
		// 배송완료(DELIVERED) 상태의 주문 항목에 한해 1회 작성 가능 (REV-001)
		if (!"DELIVERED".equals(orderItem.getItemStatus())) {
			throw new IllegalStateException("배송완료 상태의 주문 항목만 리뷰를 작성할 수 있습니다.");
		}
		if (orderItem.isReviewWritten()) {
			throw new IllegalStateException("해당 주문 항목에는 이미 리뷰를 작성하셨습니다.");
		}

		ReviewVO review = new ReviewVO();
		review.setOrderItemId(orderItemId);
		review.setGoodsId(orderItem.getGoodsId());
		review.setWriterId(writerUserId);
		review.setRating(rating);
		review.setContent(trimmedContent);

		reviewDao.insertReview(review);
		return orderItem.getGoodsId();
	}

	@Override
	public List<ReviewVO> getReviewsByGoodsId(int goodsId) {
		return reviewDao.findReviewsByGoodsId(goodsId);
	}
}
