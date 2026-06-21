package com.hango.platform.service;

import com.hango.platform.dto.auth.AuthResponse;
import com.hango.platform.dto.auth.LoginRequest;
import com.hango.platform.dto.auth.RegisterRequest;
import com.hango.platform.entity.User;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.UserRepository;
import com.hango.platform.security.JwtUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            // Tương ứng DC-01 trong SRS: email phải unique -> HTTP 409
            throw new ApiException("Email đã được sử dụng", HttpStatus.CONFLICT);
        }

        User user = User.builder()
                .email(request.getEmail())
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .role(User.UserRole.LEARNER) // Hệ thống này chỉ dành cho learner tự đăng ký
                .build();

        userRepository.save(user);

        String token = jwtUtil.generateToken(user.getId(), user.getEmail(), user.getRole().name());

        return AuthResponse.builder()
                .token(token)
                .userId(user.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .role(user.getRole().name())
                .build();
    }

    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ApiException("Email hoặc mật khẩu không đúng", HttpStatus.UNAUTHORIZED));

        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new ApiException("Email hoặc mật khẩu không đúng", HttpStatus.UNAUTHORIZED);
        }

        if (!user.getActive()) {
            throw new ApiException("Tài khoản đã bị khóa", HttpStatus.FORBIDDEN);
        }

        String token = jwtUtil.generateToken(user.getId(), user.getEmail(), user.getRole().name());

        return AuthResponse.builder()
                .token(token)
                .userId(user.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .role(user.getRole().name())
                .build();
    }
}