package kr.ac.kopo.util;

import java.io.File;
import java.nio.file.Paths;
import java.util.Set;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

/**
 * Jakarta EE 표준 Part 기반 굿즈 이미지 업로드 유틸리티 (DATA-002)
 */
public class FileUploadUtil {

	private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
	private static final long MAX_FILE_SIZE = 10L * 1024 * 1024; // 10MB
	private static final String UPLOAD_WEB_DIR = "/upload";

	public static class UploadResult {
		private final String savedPath;
		private final String originalFileName;

		public UploadResult(String savedPath, String originalFileName) {
			this.savedPath = savedPath;
			this.originalFileName = originalFileName;
		}

		public String getSavedPath() {
			return savedPath;
		}

		public String getOriginalFileName() {
			return originalFileName;
		}
	}

	public static UploadResult saveImage(Part part, HttpServletRequest request) throws Exception {
		if (part == null || part.getSize() == 0) {
			return null;
		}

		String submittedName = part.getSubmittedFileName();
		if (submittedName == null || submittedName.trim().isEmpty()) {
			return null;
		}

		String originalName = Paths.get(submittedName).getFileName().toString();
		if (part.getSize() > MAX_FILE_SIZE) {
			throw new IllegalArgumentException("이미지 파일 용량은 최대 10MB까지 업로드 가능합니다.");
		}

		int dotIdx = originalName.lastIndexOf('.');
		if (dotIdx < 0 || dotIdx == originalName.length() - 1) {
			throw new IllegalArgumentException("확장자가 없는 파일은 업로드할 수 없습니다.");
		}

		String ext = originalName.substring(dotIdx + 1).toLowerCase();
		if (!ALLOWED_EXTENSIONS.contains(ext)) {
			throw new IllegalArgumentException("허용되지 않는 이미지 형식입니다. (jpg, jpeg, png, webp만 가능)");
		}

		String savedFileName = UUID.randomUUID().toString() + "." + ext;
		String realUploadDir = request.getServletContext().getRealPath(UPLOAD_WEB_DIR);
		File dir = new File(realUploadDir);
		if (!dir.exists()) {
			dir.mkdirs();
		}

		File targetFile = new File(dir, savedFileName);
		part.write(targetFile.getAbsolutePath());

		return new UploadResult(UPLOAD_WEB_DIR + "/" + savedFileName, originalName);
	}

	public static void deleteFileIfExists(String savedPath, HttpServletRequest request) {
		if (savedPath == null || savedPath.isBlank()) {
			return;
		}
		// 정적 번들 이미지(/resources/...)는 보존하고 동적 업로드 경로(/upload/...)만 삭제
		if (!savedPath.startsWith(UPLOAD_WEB_DIR + "/")) {
			return;
		}
		try {
			String realPath = request.getServletContext().getRealPath(savedPath);
			if (realPath != null) {
				File f = new File(realPath);
				if (f.exists() && f.isFile()) {
					f.delete();
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
