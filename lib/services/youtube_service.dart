import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/content_item.dart';
import '../utils/env.dart';

class YouTubeService {
  static const String apiKey = Env.youtubeApiKey;
  static const String baseUrl = 'https://www.googleapis.com/youtube/v3';

  Future<List<ContentItem>> searchFlutterVideos({
    String query = 'flutter tutorial',
    int maxResults = 20,
    String order = 'relevance', // relevance, date, rating, viewCount
  }) async {
    if (apiKey.isEmpty) {
      throw Exception('YouTube API key not configured');
    }

    final url = Uri.parse(
        '$baseUrl/search?part=snippet&q=$query&type=video&maxResults=$maxResults&order=$order&key=$apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final items = json['items'] as List;

        // Get video details for each video
        final videoIds = items.map((item) => item['id']['videoId']).join(',');
        final detailsUrl = Uri.parse(
            '$baseUrl/videos?part=statistics,contentDetails&id=$videoIds&key=$apiKey');

        final detailsResponse = await http.get(detailsUrl);
        final detailsJson = jsonDecode(detailsResponse.body);
        final detailsItems = detailsJson['items'] as List;

        final videos = <ContentItem>[];
        for (int i = 0; i < items.length; i++) {
          final item = items[i] as Map<String, dynamic>;
          final details = detailsItems[i] as Map<String, dynamic>;

          final videoData = <String, dynamic>{
            ...item,
            'statistics': details['statistics'],
            'duration': details['contentDetails']['duration'],
          };

          videos.add(ContentItem.fromYouTube(videoData));
        }

        return videos;
      } else {
        throw Exception(
            'Failed to load YouTube videos: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching YouTube videos: $e');
      rethrow;
    }
  }

}
