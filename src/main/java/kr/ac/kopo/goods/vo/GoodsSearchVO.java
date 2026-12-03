package kr.ac.kopo.goods.vo;

import java.util.ArrayList;
import java.util.List;

public class GoodsSearchVO {

	private Integer mainTagId;
	private List<Integer> subTagIds = new ArrayList<>();
	private List<Integer> blockedMainTagIds = new ArrayList<>();
	private String keyword;
	private String sort = "latest"; // latest, price_asc, price_desc

	private int page = 1;
	private int pageSize = 8;
	private int totalCount;
	private int totalPages;
	private int startPage;
	private int endPage;

	public GoodsSearchVO() {
	}

	public void computePagination(int totalCount) {
		this.totalCount = totalCount;
		this.totalPages = (int) Math.ceil((double) totalCount / pageSize);
		if (this.totalPages < 1) {
			this.totalPages = 1;
		}
		if (this.page < 1) {
			this.page = 1;
		}
		if (this.page > this.totalPages) {
			this.page = this.totalPages;
		}
		int blockSize = 5;
		this.startPage = ((this.page - 1) / blockSize) * blockSize + 1;
		this.endPage = Math.min(this.startPage + blockSize - 1, this.totalPages);
	}

	public int getOffset() {
		return (Math.max(1, page) - 1) * pageSize;
	}

	public Integer getMainTagId() {
		return mainTagId;
	}

	public void setMainTagId(Integer mainTagId) {
		this.mainTagId = mainTagId;
	}

	public List<Integer> getSubTagIds() {
		return subTagIds;
	}

	public void setSubTagIds(List<Integer> subTagIds) {
		this.subTagIds = subTagIds;
	}

	public List<Integer> getBlockedMainTagIds() {
		return blockedMainTagIds;
	}

	public void setBlockedMainTagIds(List<Integer> blockedMainTagIds) {
		this.blockedMainTagIds = blockedMainTagIds;
	}

	public String getKeyword() {
		return keyword;
	}

	public void setKeyword(String keyword) {
		this.keyword = keyword;
	}

	public String getSort() {
		return sort;
	}

	public void setSort(String sort) {
		this.sort = sort;
	}

	public int getPage() {
		return page;
	}

	public void setPage(int page) {
		this.page = page;
	}

	public int getPageSize() {
		return pageSize;
	}

	public void setPageSize(int pageSize) {
		this.pageSize = pageSize;
	}

	public int getTotalCount() {
		return totalCount;
	}

	public int getTotalPages() {
		return totalPages;
	}

	public int getStartPage() {
		return startPage;
	}

	public int getEndPage() {
		return endPage;
	}
}
