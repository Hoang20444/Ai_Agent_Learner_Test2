package com.hango.platform.dto.exam;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
public class SubmitExamRequest {

    @NotNull
    private Long attemptId;

    @NotEmpty
    private List<AnswerSubmission> answers;

    @Data
    public static class AnswerSubmission {
        @NotNull
        private Long questionId;

        /** "A" | "B" | "C" | "D", có thể null nếu learner bỏ trống câu này. */
        private String selectedOption;
    }
}