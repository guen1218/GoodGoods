package kr.ac.kopo.tag.dao;

import java.sql.Connection;
import java.util.List;

import kr.ac.kopo.tag.vo.MainTagVO;
import kr.ac.kopo.tag.vo.SubTagVO;

public interface TagDAO {

	List<MainTagVO> findActiveMainTags();

	List<SubTagVO> findActiveSubTags();

	List<MainTagVO> findAllMainTags();

	List<SubTagVO> findAllSubTags();

	boolean isActiveMainTag(Connection conn, int mainTagId) throws Exception;

	int countActiveSubTagsByIds(Connection conn, List<Integer> subTagIds) throws Exception;

	List<Integer> findBlockedMainTagIdsByUser(int userId);

	void deleteAllBlockedTagsByUser(Connection conn, int userId) throws Exception;

	void insertBlockedTag(Connection conn, int userId, int mainTagId) throws Exception;

	// 관리자 마스터 관리용 (TAG-001)
	boolean existsMainTagName(String tagName, int excludeTagId);

	boolean existsSubTagName(String tagName, int excludeTagId);

	void insertMainTag(String tagName, String useYn) throws Exception;

	void updateMainTag(int mainTagId, String tagName, String useYn) throws Exception;

	int countGoodsByMainTag(int mainTagId);

	void deactivateMainTag(int mainTagId) throws Exception;

	void deleteMainTagPhysically(int mainTagId) throws Exception;

	void insertSubTag(String tagName, String useYn) throws Exception;

	void updateSubTag(int subTagId, String tagName, String useYn) throws Exception;

	int countGoodsBySubTag(int subTagId);

	void deactivateSubTag(int subTagId) throws Exception;

	void deleteSubTagPhysically(int subTagId) throws Exception;
}
