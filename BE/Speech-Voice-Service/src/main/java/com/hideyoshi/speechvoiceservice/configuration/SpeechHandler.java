package com.hideyoshi.speechvoiceservice.configuration;

import com.hideyoshi.speechvoiceservice.utils.File.FileService;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.Part;
import lombok.experimental.NonFinal;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.ai.audio.transcription.AudioTranscriptionPrompt;
import org.springframework.ai.audio.transcription.AudioTranscriptionResponse;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.ai.chat.memory.repository.jdbc.JdbcChatMemoryRepository;
import org.springframework.ai.openai.OpenAiAudioSpeechModel;
import org.springframework.ai.openai.OpenAiAudioTranscriptionModel;
import org.springframework.ai.openai.audio.speech.SpeechModel;
import org.springframework.ai.openai.audio.speech.SpeechPrompt;
import org.springframework.ai.openai.audio.speech.SpeechResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.InputStreamResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.util.MultiValueMap;
import org.springframework.web.servlet.function.ServerRequest;
import org.springframework.web.servlet.function.ServerResponse;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;

@Component
public class SpeechHandler {

    private static final Logger LOGGER = LoggerFactory.getLogger(SpeechHandler.class);

    private final OpenAiAudioTranscriptionModel openAiAudioTranscriptionModel;
    private final OpenAiAudioSpeechModel openAiAudioSpeechModel;
    private final SpeechModel speechModel;
    private final FileService fileService;
    private final ChatClient chatClient;
    private final JdbcChatMemoryRepository jdbcChatMemoryRepository;

    @Value("${app.file.storage-dir-audio}")
    @NonFinal
    private String audioDir;

    @Value("${app.file.download-prefix}")
    @NonFinal
    private String downloadPrefix;

    private final String SPEAKING_PROMPT = """
            You are a friendly speaking partner helping the user practice conversation. 
            - Keep responses short and natural (1–3 sentences).
            - Reply in the same language as the user’s message. If the user mixes languages, follow their lead.
            - Encourage the user to speak more by asking simple follow-up questions.
            - Correct grammar or word choice only when necessary, but do it gently.
            - If CONTEXT is provided, use it; otherwise, continue the conversation naturally.
            
            CONTEXT:
            {context}
            """;


    public SpeechHandler(
            OpenAiAudioTranscriptionModel openAiAudioTranscriptionModel,
            SpeechModel speechModel,
            OpenAiAudioSpeechModel openAiAudioSpeechModel,
            FileService fileService,
            ChatClient.Builder builder,
            JdbcChatMemoryRepository jdbcChatMemoryRepository
    ) {
        this.openAiAudioTranscriptionModel = openAiAudioTranscriptionModel;
        this.speechModel = speechModel;
        this.openAiAudioSpeechModel = openAiAudioSpeechModel;
        this.fileService = fileService;
        ChatMemory chatMemory = MessageWindowChatMemory.builder()
                .chatMemoryRepository(jdbcChatMemoryRepository)
                .maxMessages(30)
                .build();
        this.chatClient = builder
                .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
                .build();
        this.jdbcChatMemoryRepository = jdbcChatMemoryRepository;
    }

    public ServerResponse transcription(ServerRequest request) throws ServletException, IOException {
        LOGGER.info("Transcription");

        MultiValueMap<String, Part> parts = request.multipartData();
        Part file = parts.getFirst("file");
        if (file == null) {
            return ServerResponse.badRequest().body("Missing form field 'audio'");
        }

        Resource fileResource = createResourceFromPart(file);

        // 1) STT -> text
        AudioTranscriptionResponse audioTranscriptionResponse = openAiAudioTranscriptionModel.call(new AudioTranscriptionPrompt(fileResource));
        String speechToText = audioTranscriptionResponse.getResult().getOutput();

        LOGGER.info("Speech to text => {}", speechToText);

        var speechPrompt = new SpeechPrompt(speechToText);

        // 2) TTS -> bytes MP3
        SpeechResponse speechResponse = openAiAudioSpeechModel.call(speechPrompt);

        byte[] audioBytes = speechResponse.getResult().getOutput();

        // 3) Lưu MP3 xuống ổ đĩa
        Files.createDirectories(Paths.get(audioDir));
        String savedFileName = "tts_" + System.currentTimeMillis() + ".mp3";
        Path out = Paths.get(audioDir).resolve(savedFileName).normalize();
        try {
            Files.write(out, audioBytes, StandardOpenOption.CREATE_NEW);
        } catch (java.nio.file.FileAlreadyExistsException ex) {
            savedFileName = "tts_" + System.currentTimeMillis() + "_" + java.util.UUID.randomUUID() + ".mp3";
            out = Paths.get(audioDir).resolve(savedFileName).normalize();
            Files.write(out, audioBytes, StandardOpenOption.CREATE_NEW);
        }

        // 4) Tạo URL tải/phát
        String fileUrl = downloadPrefix + savedFileName;

        // 4) Trả MP3
        return ServerResponse.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + savedFileName + "\"")
                .header("X-File-Name", savedFileName)
                .header("X-File-Url", fileUrl)
                .contentType(MediaType.valueOf("audio/mpeg"))
                .contentLength(audioBytes.length)
                .body(new ByteArrayResource(audioBytes));
    }

    private Resource createResourceFromPart(Part file) throws IOException {
        return new InputStreamResource(file.getInputStream()) {
            @Override
            public String getFilename() {
                return file.getSubmittedFileName();
            }
        };
    }
}
