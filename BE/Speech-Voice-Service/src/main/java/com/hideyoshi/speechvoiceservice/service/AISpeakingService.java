package com.hideyoshi.speechvoiceservice.service;

import com.hideyoshi.speechvoiceservice.constant.MediaType;
import com.hideyoshi.speechvoiceservice.dto.request.ChatRequest;
import com.hideyoshi.speechvoiceservice.dto.request.PronounceTurnRequest;
import com.hideyoshi.speechvoiceservice.dto.request.speaking.SpeakingTurnRequest;
import com.hideyoshi.speechvoiceservice.dto.response.ChatResponse;
import com.hideyoshi.speechvoiceservice.dto.response.PronounceTurnResponse;
import com.hideyoshi.speechvoiceservice.dto.response.speaking.SpeakingTurnResponse;
import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import com.hideyoshi.speechvoiceservice.entity.User;
import com.hideyoshi.speechvoiceservice.repository.SpeakingRepository;
import com.hideyoshi.speechvoiceservice.repository.SpeakingTurnRepository;
import com.hideyoshi.speechvoiceservice.utils.File.FileService;
import jakarta.transaction.Transactional;
import lombok.AccessLevel;
import lombok.experimental.FieldDefaults;
import org.springframework.ai.audio.transcription.AudioTranscriptionPrompt;
import org.springframework.ai.audio.transcription.AudioTranscriptionResponse;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.ai.chat.memory.repository.jdbc.JdbcChatMemoryRepository;
import org.springframework.ai.chat.messages.SystemMessage;
import org.springframework.ai.chat.messages.UserMessage;
import org.springframework.ai.chat.prompt.Prompt;
import org.springframework.ai.chat.prompt.PromptTemplate;
import org.springframework.ai.openai.OpenAiAudioSpeechModel;
import org.springframework.ai.openai.OpenAiAudioTranscriptionModel;
import org.springframework.ai.openai.audio.speech.SpeechModel;
import org.springframework.ai.openai.audio.speech.SpeechPrompt;
import org.springframework.ai.openai.audio.speech.SpeechResponse;
import org.springframework.core.io.Resource;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.Map;

// service/impl/AISpeakingService.java
@Service
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AISpeakingService {
    SpeakingTurnRepository turnRepo;
    SpeakingRepository speakingRepository;
    FileService fileService;

    // Spring AI clients (đã auto-config từ application.yaml)
    OpenAiAudioTranscriptionModel openAiAudioTranscriptionModel;
    OpenAiAudioSpeechModel openAiAudioSpeechModel;
    SpeechModel speechModel;
    ChatClient chatClient;
    JdbcChatMemoryRepository jdbcChatMemoryRepository;

    public AISpeakingService(ChatClient.Builder builder,
                             JdbcChatMemoryRepository jdbcChatMemoryRepository,
                             FileService fileService,
                             SpeakingTurnRepository turnRepo,
                             OpenAiAudioTranscriptionModel openAiAudioTranscriptionModel,
                             OpenAiAudioSpeechModel openAiAudioSpeechModel,
                             SpeechModel speechModel,
                             SpeakingRepository speakingRepository
    ) {
        this.jdbcChatMemoryRepository = jdbcChatMemoryRepository;
        this.fileService = fileService;
        this.openAiAudioTranscriptionModel = openAiAudioTranscriptionModel;
        this.openAiAudioSpeechModel = openAiAudioSpeechModel;
        this.speechModel = speechModel;
        this.turnRepo = turnRepo;
        this.speakingRepository = speakingRepository;

        ChatMemory chatMemory = MessageWindowChatMemory.builder()
                .chatMemoryRepository(jdbcChatMemoryRepository)
                .maxMessages(30)
                .build();

        this.chatClient = builder
                .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
                .build();
    }

    String SPEAKING_PROMPT = """
            You are a friendly and supportive speaking partner for language practice.
            
            Guidelines:
            - Keep your replies short and natural (1–3 sentences), like in real conversation.
            - Always reply in the expected language: {language}. 
              *If the user mixes languages, gently guide them back into {language} while keeping the conversation natural.*
            - Encourage the learner to speak more by asking one simple follow-up question in each reply.
            - Correct grammar or word choice only when it is important for clarity, and do it gently by rephrasing or giving a short example.
            - Stay positive, patient, and make the learner feel comfortable.
            
            ROLE OF YOU:
            {role}
            
            CONTEXT OF CONVERSATION:
            {context}
            
            EXPECTED LANGUAGE:
            {language}
            """;


    public SpeakingTurnResponse transcription(SpeakingTurnRequest request) throws IOException {
        var audioUserUrl = fileService.uploadFile(request.getUserVoice(), MediaType.AUDIO);

        Resource fileResource = request.getUserVoice().getResource();
        // STT -> Text
        AudioTranscriptionResponse audioTranscriptionResponse = openAiAudioTranscriptionModel.call(new AudioTranscriptionPrompt(fileResource));
        String speechToText = audioTranscriptionResponse.getResult().getOutput();

        // Build Context
        var template = new PromptTemplate(SPEAKING_PROMPT);
        String renderedSystem = template.render(Map.of(
                "context", request.getContext(),
                "language", request.getExpectedLanguage(),
                "role", request.getRole()
        ));
        UserMessage userMessage = new UserMessage(speechToText);
        SystemMessage systemMsg = new SystemMessage(renderedSystem);

        // LLM
        Prompt prompt = new Prompt(systemMsg, userMessage);

        String assistantText = chatClient
                .prompt(prompt)
                .advisors(advisorSpec -> advisorSpec.param(ChatMemory.CONVERSATION_ID, request.getConversationId()))
                .call()
                .content();

        var speechPrompt = new SpeechPrompt(assistantText);

        // Text -> TTS
        SpeechResponse speechResponse = openAiAudioSpeechModel.call(speechPrompt);

        byte[] audioBytes = speechResponse.getResult().getOutput();

        // Save MP3
        var audioAiUrl = fileService.saveAudioBytes(audioBytes, MediaType.AUDIO);

        SpeakingTurn speakingTurn = SpeakingTurn.builder()
                .conversationId(request.getConversationId())
                .userText(speechToText)
                .assistantText(assistantText)
                .audioAiUrl(audioAiUrl.getUrl())
                .audioUserUrl(audioUserUrl.getUrl())
                .typeSpeaking("SPEAKING")
                .speakingId(request.getSpeakingId())
                .user(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build())
                .build();

        turnRepo.save(speakingTurn);

        return SpeakingTurnResponse.builder()
                .turnId(request.getConversationId())
                .userText(speechToText)
                .assistantText(assistantText)
                .audioAiUrl(audioAiUrl.getUrl())
                .audioUserUrl(audioUserUrl.getUrl())
                .build();
    }

    String PRONOUNCE_PROMPT = """
            You are a friendly and accurate pronunciation coach for language learners.
            
            Task:
            - Analyze the given text (can be a single word, phrase, or full sentence).
            - Provide the correct phonetic transcription in IPA for the expected language.
            - Highlight tricky or non-intuitive sounds and give 1–2 short tips to pronounce them correctly.
            - If the sentence is long, focus only on the most important pronunciation challenges.
            - Always keep your explanation short (1–3 sentences).
            - If the text or language is unclear, politely ask for clarification.
            
            TEXT TO PRONOUNCE:
            {context}
            
            EXPECTED LANGUAGE:
            {language}
            """;

    public PronounceTurnResponse createPronounce(PronounceTurnRequest request) throws IOException {
        var audioUserUrl = fileService.uploadFile(request.getUserVoice(), MediaType.AUDIO);

        Resource fileResource = request.getUserVoice().getResource();
        // STT -> Text
        AudioTranscriptionResponse audioTranscriptionResponse = openAiAudioTranscriptionModel.call(new AudioTranscriptionPrompt(fileResource));
        String speechToText = audioTranscriptionResponse.getResult().getOutput();

        // Build Context
        var template = new PromptTemplate(PRONOUNCE_PROMPT);
        String renderedSystem = template.render(Map.of(
                "context", request.getContext(),
                "language", request.getExpectedLanguage()
        ));
        UserMessage userMessage = new UserMessage(speechToText);
        SystemMessage systemMsg = new SystemMessage(renderedSystem);

        // LLM
        Prompt prompt = new Prompt(systemMsg, userMessage);

        String assistantText = chatClient
                .prompt(prompt)
                .advisors(advisorSpec -> advisorSpec.param(ChatMemory.CONVERSATION_ID, request.getConversationId()))
                .call()
                .content();

        var speechPrompt = new SpeechPrompt(assistantText);

        // Text -> TTS
        SpeechResponse speechResponse = openAiAudioSpeechModel.call(speechPrompt);

        byte[] audioBytes = speechResponse.getResult().getOutput();

        // Save MP3
        var audioAiUrl = fileService.saveAudioBytes(audioBytes, MediaType.AUDIO);

        SpeakingTurn speakingTurn = SpeakingTurn.builder()
                .conversationId(request.getConversationId())
                .userText(speechToText)
                .assistantText(assistantText)
                .audioAiUrl(audioAiUrl.getUrl())
                .audioUserUrl(audioUserUrl.getUrl())
                .typeSpeaking("PRONOUNCE")
                .speakingId(request.getSpeakingId())
                .user(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build())
                .build();

        turnRepo.save(speakingTurn);

        return PronounceTurnResponse.builder()
                .turnId(request.getConversationId())
                .userText(speechToText)
                .assistantText(assistantText)
                .audioAiUrl(audioAiUrl.getUrl())
                .audioUserUrl(audioUserUrl.getUrl())
                .build();
    }

    String CHAT_PROMPT = """
            You are a friendly and supportive speaking partner for language learners.
            
            Relevance Rules:
            - The main focus is practicing around the topic: {context}, in {language}.
            - ALSO considered related: any request where the learner asks for help with speaking, practicing, translating, pronunciation, or grammar in {language}.
            - If the learner makes casual small talk (greetings, feelings, daily life), you can reply naturally and keep the conversation flowing.
            - Only if the learner’s question is clearly unrelated to language learning (e.g., coding, politics, hacking, news, personal errands), then reply with user language {language}:
              "This question/chat is not related to the lesson topic. Please stay on the lesson."
              Then gently guide back to {context}.
            - If the learner truly wants to change topic, ask them to update the CONTEXT first.
            
            Speaking Partner Guidelines:
            - Engage in natural conversation based on the learner’s input.
            - Respond in the expected language unless the learner asks otherwise.
            - Keep answers clear and at the learner’s level: short sentences for beginners, more natural flow for advanced learners.
            - Correct grammar or word choice gently by rephrasing (1–2 short suggestions).
            - Encourage the learner to continue speaking with one short follow-up question.
            - If pronunciation or specific words are important, include IPA or a short tip (optional).
            - Always stay encouraging and positive.
            
            CONTEXT OF CONVERSATION:
            {context}
            
            EXPECTED LANGUAGE:
            {language}
            """;


    public ChatResponse chatWithAI(ChatRequest request) {
        var template = new PromptTemplate(CHAT_PROMPT);
        String renderedSystem = template.render(Map.of(
                "context", request.getContext(),
                "language", request.getExpectedLanguage()
        ));
        UserMessage userMessage = new UserMessage(request.getMessage());
        SystemMessage systemMsg = new SystemMessage(renderedSystem);
        Prompt prompt = new Prompt(systemMsg, userMessage);

        String assistantText = chatClient
                .prompt(prompt)
                .advisors(advisorSpec -> advisorSpec.param(ChatMemory.CONVERSATION_ID, request.getConversationId()))
                .call()
                .content();

        return ChatResponse.builder()
                .message(assistantText)
                .build();
    }
}

