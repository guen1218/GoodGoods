package kr.ac.kopo.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;

/**
 * 비밀번호 SHA-256 + Salt 해시 암호화 및 검증 유틸리티 (SEC-001)
 */
public class PasswordUtil {

	private static final SecureRandom RANDOM = new SecureRandom();

	public static String generateSalt() {
		byte[] saltBytes = new byte[16];
		RANDOM.nextBytes(saltBytes);
		return bytesToHex(saltBytes);
	}

	public static String hashPassword(String rawPassword, String salt) {
		if (rawPassword == null || salt == null) {
			throw new IllegalArgumentException("비밀번호와 Salt 값은 필수입니다.");
		}
		try {
			MessageDigest md = MessageDigest.getInstance("SHA-256");
			byte[] digest = md.digest((salt + rawPassword).getBytes(StandardCharsets.UTF_8));
			return bytesToHex(digest);
		} catch (Exception e) {
			throw new RuntimeException("비밀번호 암호화 처리 중 오류가 발생했습니다.", e);
		}
	}

	public static boolean verify(String rawPassword, String salt, String expectedHash) {
		if (rawPassword == null || salt == null || expectedHash == null) {
			return false;
		}
		String hashed = hashPassword(rawPassword, salt);
		return MessageDigest.isEqual(
				hashed.getBytes(StandardCharsets.UTF_8),
				expectedHash.getBytes(StandardCharsets.UTF_8));
	}

	private static String bytesToHex(byte[] bytes) {
		StringBuilder sb = new StringBuilder(bytes.length * 2);
		for (byte b : bytes) {
			sb.append(String.format("%02x", b));
		}
		return sb.toString();
	}
}
