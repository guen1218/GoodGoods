package kr.ac.kopo.tag.vo;

import java.io.Serializable;

public class SubTagVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private int subTagId;
	private String tagName;
	private String useYn;
	private String regDate;
	private int goodsCount; // 관리자용 매핑 굿즈 수

	public SubTagVO() {
	}

	public SubTagVO(int subTagId, String tagName, String useYn) {
		this.subTagId = subTagId;
		this.tagName = tagName;
		this.useYn = useYn;
	}

	public int getSubTagId() {
		return subTagId;
	}

	public void setSubTagId(int subTagId) {
		this.subTagId = subTagId;
	}

	public String getTagName() {
		return tagName;
	}

	public void setTagName(String tagName) {
		this.tagName = tagName;
	}

	public String getUseYn() {
		return useYn;
	}

	public void setUseYn(String useYn) {
		this.useYn = useYn;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public int getGoodsCount() {
		return goodsCount;
	}

	public void setGoodsCount(int goodsCount) {
		this.goodsCount = goodsCount;
	}

	@Override
	public String toString() {
		return "SubTagVO [subTagId=" + subTagId + ", tagName=" + tagName + ", useYn=" + useYn + "]";
	}
}
