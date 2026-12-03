package kr.ac.kopo.review.service;

import java.util.List;

import kr.ac.kopo.review.vo.ReviewVO;

public interface ReviewService {

	int writeReview(int writerUserId, int orderItemId, int rating, String content) throws Exception;

	List<ReviewVO> getReviewsByGoodsId(int goodsId);
}
