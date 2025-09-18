import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static GenerativeModel? _model;
  static bool _isInitialized = false;

  static void initialize() {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      
      if (apiKey != null && apiKey.isNotEmpty && apiKey != 'YOUR_GEMINI_API_KEY_HERE') {
        try {
          _model = GenerativeModel(
            model: 'gemini-1.5-flash', // Using the same model as web version
            apiKey: apiKey,
          );
          _isInitialized = true;
        } catch (e) {
          _isInitialized = false;
        }
      } else {
        _isInitialized = false;
      }
    } catch (e) {
      _isInitialized = false;
    }
  }

  static bool get isAvailable => _isInitialized && _model != null;

  static Future<List<String>> generateTitleSuggestions(String content) async {
    if (!isAvailable) {
      throw Exception('AI service is not available. Please create a .env file in the mobile directory with GEMINI_API_KEY=your_actual_api_key');
    }

    if (content.trim().length < 10) {
      throw Exception('Content is too short for title generation');
    }

    try {
      final prompt = '''Based on the following blog post content, generate 3 engaging and SEO-friendly title suggestions. Make them catchy, clear, and under 60 characters each. Return only the titles, one per line:

Content: $content

Titles:''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      
      final titles = text
          .split('\n')
          .where((title) => title.trim().isNotEmpty)
          .take(3)
          .map((title) => title.trim().replaceAll(RegExp(r'^\d+\.\s*'), ''))
          .toList();

      return titles;
    } catch (e) {
      throw Exception('Failed to generate title suggestions: $e');
    }
  }

  static Future<String> generateContent(String title, String topic, List<String> tags) async {
    if (!isAvailable) {
      throw Exception('AI service is not available. Please create a .env file in the mobile directory with GEMINI_API_KEY=your_actual_api_key');
    }

    if (title.trim().length < 3) {
      throw Exception('Title is too short for content generation');
    }

    try {
      final prompt = '''Write a comprehensive blog post with the title "$title". 
      
Topic: $topic
Tags: ${tags.join(", ")}

Please write engaging, well-structured content that includes:
- An introduction that hooks the reader
- 3-4 main sections with clear headings
- Practical examples or insights
- A conclusion that summarizes key points
- Use HTML formatting for headings, paragraphs, and lists
- Keep it between 500-800 words
- Make it informative and engaging

Content:''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      final result = response.text ?? 'Failed to generate content';
      return result;
    } catch (e) {
      if (e.toString().contains('model')) {
        throw Exception('Failed to generate content: The model is not available or there was an issue with the API request. Please check your internet connection and API key.');
      }
      throw Exception('Failed to generate content: $e');
    }
  }

  static Future<String> improveContent(String content) async {
    if (!isAvailable) {
      throw Exception('AI service is not available. Please create a .env file in the mobile directory with GEMINI_API_KEY=your_actual_api_key');
    }

    try {
      final prompt = '''Improve the following blog post content to make it more engaging, clear, and well-structured. 
      
Keep the same topic and main points but enhance:
- Clarity and readability
- Flow and structure
- Engagement and interest
- Grammar and style
- Add relevant subheadings if needed

Return the improved content in HTML format.

Original content: $content

Improved content:''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      return response.text ?? content;
    } catch (e) {
      throw Exception('Failed to improve content: $e');
    }
  }

  // Generate content outline (matching web version)
  static Future<String> generateOutline(String title, String topic) async {
    if (!isAvailable) {
      throw Exception('AI service is not available. Please create a .env file in the mobile directory with GEMINI_API_KEY=your_actual_api_key');
    }

    try {
      final prompt = '''Create a detailed outline for a blog post titled "$title" about "$topic". 
      
Return the outline in HTML format with:
- Main headings as <h2> tags
- Sub-headings as <h3> tags
- Brief descriptions for each section
- Keep it structured and easy to follow

Outline:''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      return response.text ?? 'Failed to generate outline';
    } catch (e) {
      throw Exception('Failed to generate outline: $e');
    }
  }
}
