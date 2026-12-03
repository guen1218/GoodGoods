package kr.ac.kopo.cart.vo;

import java.io.Serializable;

public class CartVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private int cartId;
	private int userId;
	private int goodsId;
	private int quantity;
	private String regDate;

	// 조인된 굿즈 및 판매자 정보
	private int sellerId;
	private String sellerNickname;
	private String mainTagName;
	private String goodsName;
	private int price;
	private int stock;
	private String imagePath;
	private String goodsStatus;

	public CartVO() {
	}

	public int getItemTotalPrice() {
		return price * quantity;
	}

	public boolean isPurchasable() {
		return "ON_SALE".equals(goodsStatus) && stock > 0 && quantity <= stock;
	}

	public int getCartId() {
		return cartId;
	}

	public void setCartId(int cartId) {
		this.cartId = cartId;
	}

	public int getUserId() {
		return userId;
	}

	public void setUserId(int userId) {
		this.userId = userId;
	}

	public int getGoodsId() {
		return goodsId;
	}

	public void setGoodsId(int goodsId) {
		this.goodsId = goodsId;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public int getSellerId() {
		return sellerId;
	}

	public void setSellerId(int sellerId) {
		this.sellerId = sellerId;
	}

	public String getSellerNickname() {
		return sellerNickname;
	}

	public void setSellerNickname(String sellerNickname) {
		this.sellerNickname = sellerNickname;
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

	public String getGoodsStatus() {
		return goodsStatus;
	}

	public void setGoodsStatus(String goodsStatus) {
		this.goodsStatus = goodsStatus;
	}
}
