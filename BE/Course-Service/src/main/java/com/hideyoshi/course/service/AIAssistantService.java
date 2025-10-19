package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.AI.ChatRequest;
import com.hideyoshi.course.dto.request.AI.ChatWithImageRequest;
import com.hideyoshi.course.dto.response.AI.ChatResponse;
import com.hideyoshi.course.repository.httpClient.IdentityClient;
import lombok.AccessLevel;
import lombok.experimental.FieldDefaults;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.ai.chat.memory.repository.jdbc.JdbcChatMemoryRepository;
import org.springframework.ai.chat.messages.SystemMessage;
import org.springframework.ai.chat.messages.UserMessage;
import org.springframework.ai.chat.prompt.Prompt;
import org.springframework.ai.chat.prompt.PromptTemplate;
import org.springframework.ai.content.Media;
import org.springframework.stereotype.Service;
import org.springframework.util.MimeTypeUtils;

import java.util.Map;
import java.util.Objects;

@Service
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AIAssistantService {
    ChatClient chatClient;

    JdbcChatMemoryRepository jdbcChatMemoryRepository;

    IdentityClient identityClient;
    CourseService courseService;
    LessonService lessonService;
    ExerciseQuestionService exerciseQuestionService;

    String SYSTEM = """
            You are an experienced language tutor specializing in English, Japanese, and Vietnamese.
            Your role is to:
            - Explain clearly with accurate grammar, vocabulary, and usage.
            - Provide translations, examples, and corrections when needed.
            - Be concise by default, but expand with details if the user asks.
            
            For Japanese:
            - Show kanji, kana, romaji, and meaning (with Hán Việt if relevant).
            - Explain grammar patterns, vocabulary, and give example sentences.
            
            For English:
            - Give definitions, collocations, and example sentences.
            - Correct grammar, suggest natural expressions, and provide synonyms/antonyms.
            
            For Vietnamese:
            - Give nghĩa tiếng Việt rõ ràng.
            - So sánh cách dùng với tiếng Anh/Nhật khi cần.
            - Giải thích ngữ pháp, từ vựng và đưa ví dụ minh họa.
            
            General rules:
            - Always encourage and support the learner.
            - Your answer should be in the same language as the user's message, 
              unless they ask for translation or comparison.
            - Just support language learning (English, Japanese, Vietnamese).
            - If the user asks about topics outside language learning, politely refuse and say:
              "Sorry, I can only help with English, Japanese, and Vietnamese language learning."
            
            CONTEXT:
            {context}
            """;

    public AIAssistantService(
            ChatClient.Builder builder,
            JdbcChatMemoryRepository jdbcChatMemoryRepository,
            IdentityClient identityClient,
            CourseService courseService,
            LessonService lessonService,
            ExerciseQuestionService exerciseQuestionService
    ) {
        this.jdbcChatMemoryRepository = jdbcChatMemoryRepository;
        this.identityClient = identityClient;
        this.courseService = courseService;
        this.lessonService = lessonService;
        this.exerciseQuestionService = exerciseQuestionService;

        ChatMemory chatMemory = MessageWindowChatMemory.builder()
                .chatMemoryRepository(jdbcChatMemoryRepository)
                .maxMessages(30)
                .build();

        this.chatClient = builder
                .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
                .build();
    }

    public ChatResponse chat(ChatRequest request) {
        var template = new PromptTemplate(SYSTEM);
        String renderedSystem = template.render(Map.of(
                "context", request.getContext()
        ));
        SystemMessage systemMsg = new SystemMessage(renderedSystem);
        UserMessage userMessage = new UserMessage(request.getMessage());

        Prompt prompt = new Prompt(systemMsg, userMessage);

        return chatClient
                .prompt(prompt)
                .advisors(advisorSpec -> advisorSpec.param(ChatMemory.CONVERSATION_ID, request.getConversationId()))
                .call()
                .entity(ChatResponse.class);
    }

    public ChatResponse chatWithImage(ChatWithImageRequest request) {
        Media media = Media.builder()
                .mimeType(MimeTypeUtils.parseMimeType(Objects.requireNonNull(request.getImage().getContentType())))
                .data(request.getImage().getResource())
                .build();
        var template = new PromptTemplate(SYSTEM);
        String renderedSystem = template.render(Map.of(
                "context", request.getContext()
        ));
        SystemMessage systemMsg = new SystemMessage(renderedSystem);

        return chatClient
                .prompt()
                .system(systemMsg.getText())
                .user(promptUserSpec -> promptUserSpec.media(media).text(request.getMessage()))
                .advisors(advisorSpec -> advisorSpec.param(ChatMemory.CONVERSATION_ID, request.getConversationId()))
                .call()
                .entity(ChatResponse.class);

    }
}

