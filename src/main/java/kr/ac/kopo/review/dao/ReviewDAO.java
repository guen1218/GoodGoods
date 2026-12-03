package kr.ac.kopo.review.dao;

import java.util.List;

import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.review.vo.ReviewVO;

public interface ReviewDAO {

	OrderItemVO findOrderItemForReview(int orderItemId);

	void insertReview(ReviewVO review) throws Exception;

	List<ReviewVO> findReviewsByGoodsId(int goodsId);
}
