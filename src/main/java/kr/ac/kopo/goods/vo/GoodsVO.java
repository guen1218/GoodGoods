package kr.ac.kopo.goods.vo;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.tag.vo.SubTagVO;

public class GoodsVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private int goodsId;
	private int sellerId;
	private String sellerLoginId;
	private String sellerNickname;
	private int mainTagId;
	private String mainTagName;
	private String goodsName;
	private String description;
	private int price;
	private int stock;
	private String imagePath;
	private String origImageName;
	private String status;
	private int viewCnt;
	private String regDate;

	// 연결된 서브태그 목록 및 상세/목록 통계 필드
	private List<SubTagVO> subTags = new ArrayList<>();
	private List<Integer> subTagIds = new ArrayList<>();
	private double avgRating;
	private int reviewCount;
	private int wishCount;

	public GoodsVO() {
	}

	public int getGoodsId() {
		return goodsId;
	}

	public void setGoodsId(int goodsId) {
		this.goodsId = goodsId;
	}

	public int getSellerId() {
		return sellerId;
	}

	public void setSellerId(int sellerId) {
		this.sellerId = sellerId;
	}

	public String getSellerLoginId() {
		return sellerLoginId;
	}

	public void setSellerLoginId(String sellerLoginId) {
		this.sellerLoginId = sellerLoginId;
	}

	public String getSellerNickname() {
		return sellerNickname;
	}

	public void setSellerNickname(String sellerNickname) {
		this.sellerNickname = sellerNickname;
	}

	public int getMainTagId() {
		return mainTagId;
	}

	public void setMainTagId(int mainTagId) {
		this.mainTagId = mainTagId;
	}

	public String getMainTagName() {
		return mainTagName;
	}

	public void setMainTagName(String mainTagName) {
		this.mainTagName = mainTagName;
	}

	public String getGoodsName() {
		return goodsName;
	}

	public void setGoodsName(String goodsName) {
		this.goodsName = goodsName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public int getPrice() {
		return price;
	}

	public void setPrice(int price) {
		this.price = price;
	}

	public int getStock() {
		return stock;
	}

	public void setStock(int stock) {
		this.stock = stock;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}

	public String getOrigImageName() {
		return origImageName;
	}

	public void setOrigImageName(String origImageName) {
		this.origImageName = origImageName;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public int getViewCnt() {
		return viewCnt;
	}

	public void setViewCnt(int viewCnt) {
		this.viewCnt = viewCnt;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public List<SubTagVO> getSubTags() {
		return subTags;
	}

	public void setSubTags(List<SubTagVO> subTags) {
		this.subTags = subTags;
	}

	public List<Integer> getSubTagIds() {
		return subTagIds;
	}

	public void setSubTagIds(List<Integer> subTagIds) {
		this.subTagIds = subTagIds;
	}

	public double getAvgRating() {
		return avgRating;
	}

	public void setAvgRating(double avgRating) {
		this.avgRating = avgRating;
	}

	public int getReviewCount() {
		return reviewCount;
	}

	public void setReviewCount(int reviewCount) {
		this.reviewCount = reviewCount;
	}

	public int getWishCount() {
		return wishCount;
	}

	public void setWishCount(int wishCount) {
		this.wishCount = wishCount;
	}
}
