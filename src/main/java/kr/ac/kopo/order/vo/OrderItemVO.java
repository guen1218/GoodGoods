package kr.ac.kopo.order.vo;

import java.io.Serializable;

public class OrderItemVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private int orderItemId;
	private int orderId;
	private int goodsId;
	private int sellerId;
	private String sellerNickname;
	private int buyerId;
	private String buyerNickname;
	private String goodsName;
	private String imagePath;
	private String mainTagName;
	private int quantity;
	private int unitPrice;
	private String itemStatus;
	private String regDate;
	private String orderDate;

	// 판매자 배송 처리용 수령지 정보
	private String receiverName;
	private String receiverPhone;
	private String deliveryAddress;
	private String deliveryMemo;

	// 5단계 리뷰 작성 여부 연동 필드
	private boolean reviewWritten;

	public OrderItemVO() {
	}

	public int getSubTotal() {
		return unitPrice * quantity;
	}

	public boolean isCancellable() {
		return "PAID".equals(itemStatus) || "PREPARING".equals(itemStatus);
	}

	public String getStatusLabel() {
		if ("PAID".equals(itemStatus)) {
			return "결제완료";
		} else if ("PREPARING".equals(itemStatus)) {
			return "배송준비";
		} else if ("SHIPPING".equals(itemStatus)) {
			return "배송중";
		} else if ("DELIVERED".equals(itemStatus)) {
			return "배송완료";
		} else if ("CANCELLED".equals(itemStatus)) {
			return "주문취소";
		}
		return itemStatus;
	}

	public int getOrderItemId() {
		return orderItemId;
	}

	public void setOrderItemId(int orderItemId) {
		this.orderItemId = orderItemId;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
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

	public String getSellerNickname() {
		return sellerNickname;
	}

	public void setSellerNickname(String sellerNickname) {
		this.sellerNickname = sellerNickname;
	}

	public int getBuyerId() {
		return buyerId;
	}

	public void setBuyerId(int buyerId) {
		this.buyerId = buyerId;
	}

	public String getBuyerNickname() {
		return buyerNickname;
	}

	public void setBuyerNickname(String buyerNickname) {
		this.buyerNickname = buyerNickname;
	}

	public String getGoodsName() {
		return goodsName;
	}

	public void setGoodsName(String goodsName) {
		this.goodsName = goodsName;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}

	public String getMainTagName() {
		return mainTagName;
	}

	public void setMainTagName(String mainTagName) {
		this.mainTagName = mainTagName;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}

	public int getUnitPrice() {
		return unitPrice;
	}

	public void setUnitPrice(int unitPrice) {
		this.unitPrice = unitPrice;
	}

	public String getItemStatus() {
		return itemStatus;
	}

	public void setItemStatus(String itemStatus) {
		this.itemStatus = itemStatus;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public String getOrderDate() {
		return orderDate;
	}

	public void setOrderDate(String orderDate) {
		this.orderDate = orderDate;
	}

	public String getReceiverName() {
		return receiverName;
	}

	public void setReceiverName(String receiverName) {
		this.receiverName = receiverName;
	}

	public String getReceiverPhone() {
		return receiverPhone;
	}

	public void setReceiverPhone(String receiverPhone) {
		this.receiverPhone = receiverPhone;
	}

	public String getDeliveryAddress() {
		return deliveryAddress;
	}

	public void setDeliveryAddress(String deliveryAddress) {
		this.deliveryAddress = deliveryAddress;
	}

	public String getDeliveryMemo() {
		return deliveryMemo;
	}

	public void setDeliveryMemo(String deliveryMemo) {
		this.deliveryMemo = deliveryMemo;
	}

	public boolean isReviewWritten() {
		return reviewWritten;
	}

	public void setReviewWritten(boolean reviewWritten) {
		this.reviewWritten = reviewWritten;
	}
}
