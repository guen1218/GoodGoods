package kr.ac.kopo.event.vo;

public class EventVO {

	private int eventId;
	private String title;
	private String subtitle;
	private String badgeText;
	private String content;
	private String bannerImage;
	private Integer mainTagId;
	private String mainTagName;
	private String periodText;
	private String status;
	private int viewCnt;
	private String regDate;

	public EventVO() {
	}

	public int getEventId() {
		return eventId;
	}

	public void setEventId(int eventId) {
		this.eventId = eventId;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getSubtitle() {
		return subtitle;
	}

	public void setSubtitle(String subtitle) {
		this.subtitle = subtitle;
	}

	public String getBadgeText() {
		return badgeText;
	}

	public void setBadgeText(String badgeText) {
		this.badgeText = badgeText;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
	}

	public String getBannerImage() {
		return bannerImage;
	}

	public void setBannerImage(String bannerImage) {
		this.bannerImage = bannerImage;
	}

	public Integer getMainTagId() {
		return mainTagId;
	}

	public void setMainTagId(Integer mainTagId) {
		this.mainTagId = mainTagId;
	}

	public String getMainTagName() {
		return mainTagName;
	}

	public void setMainTagName(String mainTagName) {
		this.mainTagName = mainTagName;
	}

	public String getPeriodText() {
		return periodText;
	}

	public void setPeriodText(String periodText) {
		this.periodText = periodText;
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
}
