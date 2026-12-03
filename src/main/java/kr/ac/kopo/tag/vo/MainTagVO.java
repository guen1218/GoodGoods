package kr.ac.kopo.tag.vo;

import java.io.Serializable;

public class MainTagVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private int mainTagId;
	private String tagName;
	private String useYn;
	private String regDate;
	private int goodsCount; // 관리자/목록 통계용 매핑 굿즈 수

	public MainTagVO() {
	}

	public MainTagVO(int mainTagId, String tagName, String useYn) {
		this.mainTagId = mainTagId;
		this.tagName = tagName;
		this.useYn = useYn;
	}

	public int getMainTagId() {
		return mainTagId;
	}

	public void setMainTagId(int mainTagId) {
		this.mainTagId = mainTagId;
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
		return "MainTagVO [mainTagId=" + mainTagId + ", tagName=" + tagName + ", useYn=" + useYn + "]";
	}
}
