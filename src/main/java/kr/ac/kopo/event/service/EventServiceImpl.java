package kr.ac.kopo.event.service;

import java.util.List;

import kr.ac.kopo.event.dao.EventDAO;
import kr.ac.kopo.event.dao.EventDAOImpl;
import kr.ac.kopo.event.vo.EventVO;

public class EventServiceImpl implements EventService {

	private final EventDAO eventDao;

	public EventServiceImpl() {
		this.eventDao = new EventDAOImpl();
	}

	@Override
	public List<EventVO> getActiveBannerEvents(int limit) {
		return eventDao.findActiveEventsForBanner(limit);
	}

	@Override
	public List<EventVO> getEventList(String statusFilter) {
		return eventDao.findEventList(statusFilter);
	}

	@Override
	public EventVO getEventDetail(int eventId, boolean incrementView) {
		if (incrementView) {
			eventDao.incrementViewCount(eventId);
		}
		return eventDao.findById(eventId);
	}

	@Override
	public int registerEvent(EventVO event) throws Exception {
		if (event == null) {
			throw new IllegalArgumentException("이벤트 정보가 올바르지 않습니다.");
		}
		String title = (event.getTitle() == null) ? "" : event.getTitle().trim();
		String subtitle = (event.getSubtitle() == null) ? "" : event.getSubtitle().trim();
		String badge = (event.getBadgeText() == null || event.getBadgeText().trim().isEmpty())
				? "스페셜 이벤트" : event.getBadgeText().trim();
		String period = (event.getPeriodText() == null || event.getPeriodText().trim().isEmpty())
				? "상시 진행" : event.getPeriodText().trim();
		String content = (event.getContent() == null) ? "" : event.getContent().trim();

		if (title.isEmpty() || title.length() > 100) {
			throw new IllegalArgumentException("이벤트 제목은 1~100자 이내로 입력해주세요.");
		}
		if (subtitle.isEmpty() || subtitle.length() > 200) {
			throw new IllegalArgumentException("한 줄 요약 설명은 1~200자 이내로 입력해주세요.");
		}
		if (content.isEmpty() || content.length() > 2000) {
			throw new IllegalArgumentException("상세 안내 내용은 1~2000자 이내로 입력해주세요.");
		}

		event.setTitle(title);
		event.setSubtitle(subtitle);
		event.setBadgeText(badge);
		event.setPeriodText(period);
		event.setContent(content);
		if (!"ENDED".equals(event.getStatus())) {
			event.setStatus("ACTIVE");
		}
		return eventDao.insertEvent(event);
	}

	@Override
	public void changeEventStatus(int eventId, String newStatus) throws Exception {
		if (!"ACTIVE".equals(newStatus) && !"ENDED".equals(newStatus)) {
			throw new IllegalArgumentException("변경 가능한 이벤트 상태는 진행중 또는 종료됨입니다.");
		}
		EventVO existing = eventDao.findById(eventId);
		if (existing == null) {
			throw new IllegalArgumentException("존재하지 않는 이벤트입니다.");
		}
		eventDao.updateEventStatus(eventId, newStatus);
	}
}
