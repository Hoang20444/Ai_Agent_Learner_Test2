package com.hango.platform.security;

import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.Authentication;

public class SecurityUtil {

    private SecurityUtil() {}

    /**
     * Lấy userId của người dùng hiện tại từ JWT đã được JwtAuthFilter xác thực.
     * Hỗ trợ ép kiểu an toàn từ cả String và Long để tránh lỗi ClassCastException.
     */
    public static Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            return null;
        }

        Object principal = authentication.getPrincipal();
        
        // 1. Nếu principal đã là kiểu Long sẵn (Trường hợp lý tưởng)
        if (principal instanceof Long) {
            return (Long) principal;
        } 
        
        // 2. Nếu principal là String (Do bộ lọc JwtAuthFilter nhét chuỗi ID hoặc Username vào)
        if (principal instanceof String) {
            String principalStr = (String) principal;
            if ("anonymousUser".equals(principalStr)) {
                return null; // Người dùng chưa đăng nhập (Request ẩn danh)
            }
            try {
                return Long.valueOf(principalStr); // Ép chuỗi số thành Long
            } catch (NumberFormatException e) {
                // Nếu chuỗi là tên đăng nhập chữ (e.g. "admin"), không parse được ra số
                return null; 
            }
        }
        
        return null;
    }
}