package com.hideyoshi.aiassistantservice.service;

import com.hideyoshi.aiassistantservice.constant.MediaType;
import com.hideyoshi.aiassistantservice.dto.request.AI.ChatWithImageRequest;
import com.hideyoshi.aiassistantservice.dto.response.AI.ChatResponse;
import com.hideyoshi.aiassistantservice.dto.response.AI.WritingEvalResponse;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hideyoshi.aiassistantservice.entity.User;
import com.hideyoshi.aiassistantservice.entity.Writing;
import com.hideyoshi.aiassistantservice.entity.WritingTurn;
import com.hideyoshi.aiassistantservice.repository.WritingTurnRepository;
import com.hideyoshi.aiassistantservice.utils.File.FileService;
import lombok.AccessLevel;
import lombok.experimental.FieldDefaults;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.ai.chat.memory.repository.jdbc.JdbcChatMemoryRepository;
import org.springframework.ai.chat.messages.SystemMessage;
import org.springframework.ai.content.Media;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.util.MimeTypeUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.Iterator;
import java.util.Map;
import java.util.Objects;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AIAssistantService {

    ChatClient chatClient;
    JdbcChatMemoryRepository jdbcChatMemoryRepository;
    ObjectMapper mapper = new ObjectMapper();
    WritingTurnRepository writingTurnRepository;

    /* ================= SYSTEM PROMPTS ================= */

    // Q&A: chỉ trả lời ngắn gọn đúng câu hỏi, không markdown/JSON/code fence
    SystemMessage QA_STRICT_SYSTEM = new SystemMessage("""
            You are a concise English/Japanese language QA assistant.
            Answer ONLY what is explicitly asked. No greetings, no preambles.
            Do NOT output JSON or Markdown code fences. Return plain text only.
            If multiple sub-questions exist, answer each briefly (max 1 sentence).
            Do NOT provide examples unless the user explicitly asks for one.
            Use provided context/OCR only if directly relevant; otherwise ignore it.
            If the question is outside English/Japanese language learning, reply:
            Sorry, I can only help with English and Japanese language learning.
            Respond in the same language as the question. Max ~50 words.
            """);

    // Vision: trích xuất text từ ảnh (dùng cho Q&A & Writing)
    SystemMessage VISION_EXTRACTOR_SYSTEM = new SystemMessage("""
            You are a vision-language extractor.
            From the provided image, READ visible text and return compact minified JSON:
            {"language":"English|Japanese|unknown","text":"<transcribed>","notes":"<short context or empty>"}
            Rules:
            - Return ONLY minified JSON on one line.
            - If nothing meaningful: {"language":"unknown","text":"","notes":"no_text_detected"}
            """);

    // Normalizer: tạo spec chuẩn cho Writing
    SystemMessage NORMALIZER_SYSTEM = new SystemMessage("""
            Task: Normalize inputs into a Writing spec. Return ONLY minified JSON:
            {"language":"English|Japanese","taskType":"essay|email|report|cover_letter|summary|sakubun|general_writing",
             "prompt":"string","level":"A2|B1|B2|C1|IELTS x.x|JLPT Nx|unknown","audience":"string",
             "tone":"formal|neutral|friendly|persuasive|academic|丁寧",
             "length":{"minWords":number,"maxWords":number},
             "rubric":["Content/Task","Organization","Vocabulary","Grammar"],
             "mustInclude":[],"dontInclude":[],"outputs":["score","feedback","corrections","rewrite"],
             "userDraft":"string","constraints":["no plagiarism","preserve meaning in rewrite"]}
            Rules:
            - Detect language from inputs (default English if unknown).
            - If fields missing: set sensible defaults (tone=neutral; rubric as given).
            - Merge drafts: image text + user message (append user message).
            """);

    // Writing Tutor: chấm/nhận xét/sửa/viết lại
    SystemMessage WRITING_TUTOR_SYSTEM = new SystemMessage("""
            You are an AI Writing Tutor for English/Japanese.
                Produce ONLY one minified JSON line with EXACT keys:
                {"score":"string","level":"string","feedback":"string","corrections":"string","rewritten":"string"}
            
                Language rules:
                - "feedback": Vietnamese ONLY (tiếng Việt, tự nhiên, rõ ràng).
                - "score", "level", "corrections", "rewritten": English ONLY.
            
                Scoring/writing rules:
                - Score may include score/10 (e.g., "8/10", "9/10").
                - Level can be CEFR/JLPT/other (e.g., "IELTS 8.0", "JLPT N2", "C1").
                - Corrections: concise bullet-like lines or short paragraphs (EN).
                - Rewritten: a polished, natural rewrite (EN) that preserves meaning.
                - If any field is missing: fill with "" (empty).
                - No Markdown, no extra text, no code fences.
            """);
    private final FileService fileService;

    public AIAssistantService(ChatClient.Builder builder,
                              JdbcChatMemoryRepository jdbcChatMemoryRepository, FileService fileService, WritingTurnRepository writingTurnRepository) {
        this.jdbcChatMemoryRepository = jdbcChatMemoryRepository;
        this.writingTurnRepository = writingTurnRepository;

        ChatMemory chatMemory = MessageWindowChatMemory.builder()
                .chatMemoryRepository(jdbcChatMemoryRepository)
                .maxMessages(30)
                .build();

        this.chatClient = builder
                .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
                .build();
        this.fileService = fileService;
    }

    /* ================= PUBLIC APIs ================= */

    /**
     * 1) Hỏi đáp với AI → trả về String gói trong ChatResponse (message)
     */
    public ChatResponse askAi(ChatWithImageRequest req) {
        String conversationId = safeConv(req.getConversationId());

        // OCR (nếu có ảnh)
        String imageText = extractImageTextIfAny(req.getImage(), conversationId);

        String question = safe(req.getQuestion());
        String ctxMsg = safe(req.getMessage());

        String focusedUser = ("""
                Question:
                %s
                
                Context (use ONLY if directly relevant):
                %s
                
                Image text (use ONLY if directly relevant):
                %s
                """).formatted(
                question.isBlank() ? "(no explicit question provided)" : question,
                ctxMsg.isBlank() ? "(none)" : ctxMsg,
                imageText.isBlank() ? "(none)" : imageText
        ).trim();

        String raw = chatClient
                .prompt()
                .system(QA_STRICT_SYSTEM.getText())
                .user(focusedUser)
                .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, conversationId))
                .call()
                .content();

        String cleaned = toPlainAnswer(raw, fallbackAck(question + " " + ctxMsg));
        return ChatResponse.builder().message(cleaned).build();
    }

    /**
     * 2) AI nhận xét/chấm điểm/gợi ý/viết lại → trả về 4 field String (clean)
     */
    public WritingEvalResponse evaluateWriting(ChatWithImageRequest req) throws IOException {
        String conversationId = safeConv(req.getConversationId());

        String visionJson = extractFromImageIfAny(req.getImage(), conversationId);

        String normalizeInput = """
                Vision JSON:
                """ + visionJson + """
                
                User hint:
                """ + safe(req.getQuestion()) + """
                
                Extra user draft:
                """ + safe(req.getMessage());

        String specJson = chatClient
                .prompt()
                .system(NORMALIZER_SYSTEM.getText())
                .user(normalizeInput.isBlank()
                        ? "Vision JSON: {}\nUser hint:\n\nExtra user draft:\n"
                        : normalizeInput)
                .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, conversationId))
                .call()
                .content();

        // YÊU CẦU JSON CHUẨN + RÀNG BUỘC NGÔN NGỮ
        String tutorJson = chatClient
                .prompt()
                .system(WRITING_TUTOR_SYSTEM.getText())
                .user("Here is the normalized spec for the Writing with AI task:\n" + specJson)
                .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, conversationId))
                .call()
                .content();

        // Bóc code fence nếu có + repair JSON nếu cần
        String compact = stripCodeFences(tutorJson).trim();
        JsonNode root = coerceToTargetJson(compact);

        String score = text(root, "score");
        String level = text(root, "level");
        String feedback = text(root, "feedback");     // VIETNAMESE (đã ép từ prompt)
        String corrections = text(root, "corrections");  // EN
        String rewritten = text(root, "rewritten");    // EN

        WritingTurn writingTurn = WritingTurn.builder()
                .conversationId(req.getConversationId())
                .context(req.getQuestion())
                .message(req.getMessage())
                .score(score)
                .level(level)
                .feedback(feedback)
                .corrections(corrections)
                .rewritten(rewritten)
                .user(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build())
                .writing(Writing.builder().id(req.getWritingId()).build())
                .build();

        var imageUrl = fileService.uploadFile(req.getImage(), MediaType.IMAGE);
        writingTurn.setImageUrl(imageUrl.getUrl());
        writingTurnRepository.save(writingTurn);

        return WritingEvalResponse.builder()
                .score(nv(score))
                .level(nv(level))
                .feedback(nv(feedback))
                .corrections(nv(corrections))
                .rewritten(nv(rewritten))
                .build();
    }

    private JsonNode coerceToTargetJson(String s) {
        // 1) Thử parse trực tiếp
        try {
            JsonNode node = mapper.readTree(s);
            return normalizeSchema(node);
        } catch (Exception ignore) {}

        // 2) Nếu hỏng: nhờ model “sửa JSON” về đúng schema (1-shot, không vòng lặp)
        String repaired = chatClient
                .prompt()
                .system("""
                Convert ANY input into EXACTLY this minified JSON (fill missing with "") and return ONLY one line:
                {"score":"string","level":"string","feedback":"string","corrections":"string","rewritten":"string"}
                """)
                .user(s == null ? "" : s)
                .call()
                .content();

        String compact = stripCodeFences(repaired).trim();
        try {
            JsonNode node = mapper.readTree(compact);
            return normalizeSchema(node);
        } catch (Exception e) {
            // 3) Vẫn lỗi: trả khung rỗng để không vỡ API
            return mapper.createObjectNode()
                    .put("score","")
                    .put("level","")
                    .put("feedback","")
                    .put("corrections","")
                    .put("rewritten","");
        }
    }

    private JsonNode normalizeSchema(JsonNode node) {
        // Bảo đảm đủ 5 key & đều là string
        var obj = mapper.createObjectNode();
        obj.put("score",       text(node, "score"));
        obj.put("level",       text(node, "level"));
        obj.put("feedback",    text(node, "feedback"));
        obj.put("corrections", text(node, "corrections"));
        obj.put("rewritten",   text(node, "rewritten"));
        return obj;
    }


    /* ================= Helpers ================= */

    private String extractImageTextIfAny(MultipartFile image, String conversationId) {
        if (image == null || image.isEmpty()) return "";
        String json = extractFromImageIfAny(image, conversationId);
        return chatClient
                .prompt()
                .system("From the following JSON, return ONLY the value of the 'text' field as raw text. No quotes, no extra. No markdown.")
                .user(json.isBlank() ? "{\"text\":\"\"}" : json)
                .call()
                .content();
    }

    private String extractFromImageIfAny(MultipartFile image, String conversationId) {
        if (image == null || image.isEmpty())
            return "{\"language\":\"unknown\",\"text\":\"\",\"notes\":\"no_image\"}";
        Media media = toMedia(image);
        return chatClient
                .prompt()
                .system(VISION_EXTRACTOR_SYSTEM.getText())
                .user(u -> u
                        .text("Please read and transcribe all visible text from the attached image.")
                        .media(media)
                )
                .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, conversationId))
                .call()
                .content();
    }

    private Media toMedia(MultipartFile file) {
        return Media.builder()
                .mimeType(MimeTypeUtils.parseMimeType(Objects.requireNonNull(file.getContentType())))
                .data(file.getResource())
                .build();
    }

    private static String safe(String s) {
        return s == null ? "" : s.trim();
    }

    private static String safeConv(String id) {
        return (id == null || id.isBlank()) ? "default-conv" : id;
    }

    /* ====== Cleaners to force plain text output for askAi ====== */

    private static String toPlainAnswer(String raw, String fallback) {
        if (raw == null) return fallback;
        String s = stripCodeFences(raw).trim();

        // Nếu model vẫn trả JSON, cố gắng lấy "message" hoặc fallback
        if ((s.startsWith("{") || s.startsWith("["))) {
            String m = extractJsonMessage(s);
            if (!m.isBlank()) return m.trim();
            return fallback;
        }
        s = s.replaceAll("^\"|\"$", ""); // bỏ quote bao ngoài nếu có
        return s.trim().isEmpty() ? fallback : s.trim();
    }

    private static String stripCodeFences(String s) {
        Pattern p = Pattern.compile("(?s)```(?:[a-zA-Z]+)?\\s*(.*?)\\s*```");
        Matcher m = p.matcher(s);
        if (m.find()) return m.group(1);
        return s;
    }

    private static String extractJsonMessage(String s) {
        try {
            Matcher m = Pattern.compile("\"message\"\\s*:\\s*\"([\\s\\S]*?)\"").matcher(s);
            if (m.find()) {
                String v = m.group(1);
                v = v.replace("\\n", "\n").replace("\\\"", "\"").replace("\\\\", "\\");
                return v;
            }
        } catch (Exception ignore) {
        }
        return "";
    }

    private static String fallbackAck(String q) {
        String lower = q == null ? "" : q.toLowerCase();
        boolean looksVi = lower.matches(".*[àáạảãâầấậẩẫăằắặẳẵđèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹ].*")
                || lower.contains("viết") || lower.contains("ảnh");
        if (looksVi) return "Được rồi. Tôi sẽ hướng dẫn bạn viết.";
        boolean looksJp = q != null && q.matches(".*[ぁ-んァ-ン一-龯].*");
        if (looksJp) return "了解しました。書き方を案内します。";
        return "Got it. I’ll guide you.";
    }

    /* ========== Parse Writing Tutor output (JSON-first, fallback headings) ========== */

    record EvalFields(String score, String level, String feedback, String corrections, String rewritten) {
    }

    private EvalFields parseEvalOutput(String tutorOutput) {
        if (tutorOutput == null) return new EvalFields("", "", "", "", "");

        String raw = stripCodeFences(tutorOutput).trim();

        // 1) Ưu tiên: nếu là JSON => parse chắc chắn
        if (raw.startsWith("{")) {
            try {
                JsonNode root = mapper.readTree(raw);

                String score = text(root, "score");

                String level = text(root, "level");

                String feedback = textFlexible(root, "feedback");

                String corrections = "";
                JsonNode corr = firstNode(root, "corrections", "correction", "errors");
                if (corr != null) {
                    corrections = stringifyCorrections(corr);
                }

                String rewritten = text(root, "rewritten");
                if (rewritten.isBlank()) rewritten = text(root, "rewrite");
                if (rewritten.isBlank()) rewritten = text(root, "rewriteText");

                return new EvalFields(nv(score), nv(level), nv(feedback), nv(corrections), nv(rewritten));
            } catch (Exception ignore) {
                // rơi xuống fallback headings
            }
        }

        // 2) Fallback: parser theo heading 1) 2) 3) 4)
        ParsedWriting p = ParsedWriting.parse(raw);
        String score = p.score.isBlank() ? p.level : p.score;
        return new EvalFields(nv(score), nv(p.level), nv(p.feedback), nv(p.corrections), nv(p.rewritten));
    }

    private static String nv(String s) {
        return s == null ? "" : s;
    }

    private String text(JsonNode node, String key) {
        if (node == null || key == null) return "";
        JsonNode n = node.get(key);
        if (n == null || n.isNull()) return "";
        if (n.isTextual()) return n.asText();
        return n.toString();
    }

    private String textFlexible(JsonNode node, String key) {
        if (node == null) return "";
        JsonNode n = node.get(key);
        if (n == null || n.isNull()) return "";
        if (n.isTextual()) return n.asText();
        if (n.isArray()) {
            StringBuilder sb = new StringBuilder();
            for (JsonNode el : n) {
                if (sb.length() > 0) sb.append("\n");
                sb.append(el.isTextual() ? el.asText() : el.toString());
            }
            return sb.toString();
        }
        if (n.isObject()) {
            StringBuilder sb = new StringBuilder();
            Iterator<Map.Entry<String, JsonNode>> it = n.fields();
            while (it.hasNext()) {
                Map.Entry<String, JsonNode> e = it.next();
                if (sb.length() > 0) sb.append("\n");
                sb.append("- ").append(e.getKey()).append(": ");
                sb.append(e.getValue().isTextual() ? e.getValue().asText() : e.getValue().toString());
            }
            return sb.toString();
        }
        return n.toString();
    }

    private JsonNode firstNode(JsonNode node, String... keys) {
        if (node == null || keys == null) return null;
        for (String k : keys) {
            JsonNode n = node.get(k);
            if (n != null && !n.isNull()) return n;
        }
        return null;
    }

    private String stringifyCorrections(JsonNode corr) {
        if (corr == null || corr.isNull()) return "";
        StringBuilder sb = new StringBuilder();
        if (corr.isTextual()) {
            return corr.asText();
        } else if (corr.isArray()) {
            for (JsonNode el : corr) {
                if (sb.length() > 0) sb.append("\n");
                if (el.isTextual()) {
                    sb.append("- ").append(el.asText());
                } else if (el.isObject()) {
                    String err = text(el, "error");
                    String fix = text(el, "fix");
                    if (!err.isBlank() || !fix.isBlank()) {
                        sb.append("- ").append(err.isBlank() ? "" : err);
                        if (!fix.isBlank()) sb.append(" → ").append(fix);
                    } else {
                        sb.append("- ").append(el.toString());
                    }
                } else {
                    sb.append("- ").append(el.toString());
                }
            }
        } else if (corr.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> it = corr.fields();
            while (it.hasNext()) {
                Map.Entry<String, JsonNode> e = it.next();
                if (sb.length() > 0) sb.append("\n");
                sb.append("- ").append(e.getKey()).append(": ");
                sb.append(e.getValue().isTextual() ? e.getValue().asText() : e.getValue().toString());
            }
        } else {
            return corr.toString();
        }
        return sb.toString();
    }

    /* ========== Fallback parser theo heading ========== */

    static class ParsedWriting {
        String language = "EN";
        String level = "";
        String score = "";
        String feedback = "";
        String corrections = "";
        String rewritten = "";

        static ParsedWriting parse(String out) {
            ParsedWriting p = new ParsedWriting();
            if (out == null) return p;

            String s = out.trim();

            String[] parts = s.split("(?m)^(\\s*1\\)\\s*|\\s*Score\\s*/\\s*Level\\s*|\\s*Score\\s*:)", 2);
            if (parts.length == 2) s = parts[1];

            String[] segs = s.split("(?m)^\\s*[2\\)]\\s*|^\\s*Feedback\\b");
            if (segs.length >= 2) {
                p.score = segs[0].trim();
                String rest = s.substring(s.indexOf(segs[1]));
                String[] segs2 = rest.split("(?m)^\\s*[3\\)]\\s*|^\\s*Corrections\\b");
                if (segs2.length >= 2) {
                    p.feedback = segs2[0].trim();
                    String rest2 = rest.substring(rest.indexOf(segs2[1]));
                    String[] segs3 = rest2.split("(?m)^\\s*[4\\)]\\s*|^\\s*Rewritten\\b");
                    if (segs3.length >= 2) {
                        p.corrections = segs3[0].trim();
                        p.rewritten = rest2.substring(rest2.indexOf(segs3[1])).trim();
                    } else {
                        p.corrections = rest2.trim();
                    }
                } else {
                    p.feedback = rest.trim();
                }
            } else {
                p.feedback = s;
            }

            String head = p.score.toLowerCase();
            if (head.contains("ielts")) p.level = grabFirst(head, "ielts\\s*[0-9](\\.[0-9])?");
            else if (head.contains("jlpt")) p.level = grabFirst(head, "jlpt\\s*n[1-5]");
            else if (head.matches(".*\\b[0-9]{1,2}\\s*/\\s*10\\b.*"))
                p.score = grabFirst(head, "[0-9]{1,2}\\s*/\\s*10");

            boolean looksJP = s.matches(".*[ぁ-んァ-ン一-龯].*");
            p.language = looksJP ? "JP" : "EN";

            return p;
        }

        private static String grabFirst(String s, String regex) {
            java.util.regex.Matcher m = java.util.regex.Pattern.compile(regex).matcher(s);
            if (m.find()) return m.group();
            return "";
        }
    }
}
