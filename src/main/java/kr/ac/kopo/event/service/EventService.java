package kr.ac.kopo.event.service;

import java.util.List;

import kr.ac.kopo.event.vo.EventVO;

public interface EventService {

	List<EventVO> getActiveBannerEvents(int limit);

	List<EventVO> getEventList(String statusFilter);

	EventVO getEventDetail(int eventId, boolean incrementView);

	int registerEvent(EventVO event) throws Exception;

	void changeEventStatus(int eventId, String newStatus) throws Exception;
}
