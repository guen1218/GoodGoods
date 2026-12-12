package kr.ac.kopo.event.dao;

import java.util.List;

import kr.ac.kopo.event.vo.EventVO;

public interface EventDAO {

	List<EventVO> findActiveEventsForBanner(int limit);

	List<EventVO> findEventList(String statusFilter);

	EventVO findById(int eventId);

	void incrementViewCount(int eventId);

	int insertEvent(EventVO vo) throws Exception;

	void updateEventStatus(int eventId, String status) throws Exception;
}
