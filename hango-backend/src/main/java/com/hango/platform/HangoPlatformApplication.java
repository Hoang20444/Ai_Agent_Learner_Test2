package com.hango.platform;

import com.hango.platform.config.JwtProperties;
import com.hango.platform.config.GeminiProperties; // <-- Thêm dòng import này
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.cache.annotation.EnableCaching;

@SpringBootApplication
@EnableCaching
@EnableConfigurationProperties({JwtProperties.class, GeminiProperties.class}) // <-- Sửa thành mảng chứa cả 2 class cấu hình
public class HangoPlatformApplication {

    public static void main(String[] args) {
        SpringApplication.run(HangoPlatformApplication.class, args);
    }
}