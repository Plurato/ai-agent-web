package Maven.Project.chat;

import Maven.Project.chat.dto.ChatRequest;
import Maven.Project.chat.dto.ChatResponse;
import Maven.Project.chat.service.ChatService;
import Maven.Project.common.ApiResponse;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    /**
     * 发送聊天消息
     * 
     * @param request 包含 message 和 systemPrompt 的请求体
     * @return AI 的回复
     */
    @PostMapping
    public ApiResponse<ChatResponse> chat(@RequestBody ChatRequest request) {
        if (request.getMessage() == null || request.getMessage().trim().isEmpty()) {
            return ApiResponse.fail(400, "消息内容不能为空");
        }

        try {
            String reply = chatService.chat(
                request.getMessage().trim(),
                request.getSystemPrompt()
            );
            
            return ApiResponse.ok(ChatResponse.builder()
                    .reply(reply)
                    .build());
        } catch (Exception e) {
            return ApiResponse.fail(500, "AI 服务暂时不可用: " + e.getMessage());
        }
    }
}
