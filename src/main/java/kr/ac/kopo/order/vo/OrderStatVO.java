package kr.ac.kopo.order.vo;

import java.io.Serializable;

public class OrderStatVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private String label;
	private int orderCount;
	private long salesAmount;

	public OrderStatVO() {
	}

	public OrderStatVO(String label, int orderCount, long salesAmount) {
		this.label = label;
		this.orderCount = orderCount;
		this.salesAmount = salesAmount;
	}

	public String getLabel() {
		return label;
	}

	public void setLabel(String label) {
		this.label = label;
	}

	public int getOrderCount() {
		return orderCount;
	}

	public void setOrderCount(int orderCount) {
		this.orderCount = orderCount;
	}

	public long getSalesAmount() {
		return salesAmount;
	}

	public void setSalesAmount(long salesAmount) {
		this.salesAmount = salesAmount;
	}
}
