package com.hango.platform.controller;

import com.hango.platform.dto.auth.AuthResponse;
import com.hango.platform.dto.auth.LoginRequest;
import com.hango.platform.dto.auth.RegisterRequest;
import com.hango.platform.service.AuthService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    // Inject AuthService thật vào thay vì code giả lập Map bằng tay
    private final AuthService authService;

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@RequestBody RegisterRequest request) {
        // Luồng chạy chuẩn: Đọc dữ liệu DTO -> Lưu DB -> Trả về Token và thông tin user
        return ResponseEntity.ok(authService.register(request));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@RequestBody LoginRequest request) {
        // Luồng chạy chuẩn: Kiểm tra tài khoản trong DB -> So sánh Bcrypt Password -> Trả về Token xịn
        return ResponseEntity.ok(authService.login(request));
    }
}