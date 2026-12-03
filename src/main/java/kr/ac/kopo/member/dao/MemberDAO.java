package kr.ac.kopo.member.dao;

import java.sql.Connection;
import java.util.List;

import kr.ac.kopo.member.vo.MemberVO;

public interface MemberDAO {

	boolean existsByLoginId(String loginId);

	void insertMember(MemberVO member) throws Exception;

	MemberVO findByLoginId(String loginId);

	MemberVO findByUserId(int userId);

	void updateMemberInfo(MemberVO member) throws Exception;

	void updateMemberInfoWithPassword(MemberVO member) throws Exception;

	int countActiveTransactionsByUser(Connection conn, int userId) throws Exception;

	void withdrawMember(Connection conn, int userId) throws Exception;

	List<MemberVO> findMembersForAdmin(String keyword, String statusFilter);

	void updateMemberStatus(int userId, String status) throws Exception;
}
