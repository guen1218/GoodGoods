package kr.ac.kopo.member.service;

import java.util.List;

import kr.ac.kopo.member.vo.MemberVO;

public interface MemberService {

	boolean isLoginIdAvailable(String loginId);

	void registerMember(MemberVO member, String rawPassword) throws Exception;

	MemberVO login(String loginId, String rawPassword);

	MemberVO getMemberById(int userId);

	MemberVO updateMember(int userId, String currentPassword, MemberVO formVO, String newPassword) throws Exception;

	void withdrawMember(int userId, String currentPassword) throws Exception;

	List<MemberVO> searchMembersForAdmin(String keyword, String statusFilter);

	void changeMemberStatusByAdmin(int targetUserId, String newStatus) throws Exception;
}
