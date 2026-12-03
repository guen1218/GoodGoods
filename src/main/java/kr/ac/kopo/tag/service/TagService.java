package kr.ac.kopo.tag.service;

import java.util.List;

import kr.ac.kopo.tag.vo.MainTagVO;
import kr.ac.kopo.tag.vo.SubTagVO;

public interface TagService {

	List<MainTagVO> getActiveMainTags();

	List<SubTagVO> getActiveSubTags();

	List<MainTagVO> getAllMainTags();

	List<SubTagVO> getAllSubTags();

	List<Integer> getUserBlockedTagIds(int userId);

	List<Integer> saveUserBlockedTags(int userId, List<Integer> mainTagIds) throws Exception;

	List<Integer> filterValidActiveMainTagIds(List<Integer> candidateIds);

	// 관리자 마스터 관리용 (TAG-001)
	void addTagByAdmin(String targetType, String tagName, String useYn) throws Exception;

	void updateTagByAdmin(String targetType, int tagId, String tagName, String useYn) throws Exception;

	String deleteOrDeactivateTagByAdmin(String targetType, int tagId) throws Exception;
}
