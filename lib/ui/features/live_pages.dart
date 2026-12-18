import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/sound_controller.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/notification_service.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

bool _supportsEmbeddedContent() => kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

Future<void> _openExternally(String url) async {
  final uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw 'تعذر فتح الرابط: $url';
  }
}

class MeetingsPage extends ConsumerWidget {
  const MeetingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final canManage = Permissions.can(user, Permission.manageMeetings);
    final meetings = [...s.meetings]..sort((a, b) => a.startsAt.compareTo(b.startsAt));

    return Column(children: [
      PageHeader(
        title: 'الميتنجات',
        subtitle: 'اعقد اجتماع مباشر مع الطلاب أو انضم للمحادثة من داخل التطبيق',
        actions: [
          if (canManage)
            IconButton(
              tooltip: tx('إضافة ميتنج'),
              icon: const Icon(Icons.add),
              onPressed: () => _showAddMeeting(context, ref, s),
            ),
        ],
      ),
      if (meetings.isEmpty)
        const Expanded(child: EmptyView(title: 'لا توجد ميتنجات', message: 'ستظهر هنا اجتماعات الدكاترة القادمة', icon: Icons.video_call_outlined))
      else
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: meetings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final m = meetings[i];
              final course = s.courses.firstWhere((c) => c.id == m.courseId, orElse: () => s.courses.first);
              final doctor = s.users.firstWhere((u) => u.id == m.doctorId, orElse: () => s.users.first);
              final stateColor = switch (m.state) {
                MeetingState.scheduled => AppColors.blue,
                MeetingState.live => AppColors.success,
                MeetingState.ended => AppColors.muted,
              };
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.video_call_outlined, color: AppColors.blue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        AppText(m.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        AppText('${tx(course.name)} · ${userName(doctor)}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      ])),
                      StatusChip(tx(m.state.label), stateColor),
                    ]),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.muted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: AppText(
                              '${AppConfig.date(m.startsAt)} · ${AppConfig.time(TimeOfDay.fromDateTime(m.startsAt))}',
                              style: const TextStyle(fontSize: 11, color: AppColors.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ]),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.schedule_outlined, size: 15, color: AppColors.muted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: AppText('${m.durationMinutes} دقيقة', style: const TextStyle(fontSize: 11, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: OutlinedButton.icon(
                        onPressed: m.state == MeetingState.ended
                            ? null
                            : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MeetingRoomPage(meeting: m))),
                        icon: const Icon(Icons.video_call, size: 18),
                        label: AppText(tx(m.state == MeetingState.live ? 'انضم الآن' : 'دخول الغرفة')),
                      )),
                      if (canManage && m.state != MeetingState.ended) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: tx(m.state == MeetingState.live ? 'إنهاء الميتنج' : 'بدء الميتنج'),
                          icon: Icon(m.state == MeetingState.live ? Icons.stop_circle_outlined : Icons.play_circle_outlined),
                          onPressed: () {
                            final next = m.state == MeetingState.live ? MeetingState.ended : MeetingState.live;
                            ref.read(appProvider.notifier).updateMeeting(m.copyWith(state: next));
                            if (next == MeetingState.live) {
                              NotificationService.instance.show(
                                id: m.id.hashCode.remainder(100000).abs(),
                                title: tx('مكالمة ميتنج'),
                                body: '${m.title} · ${tx('انضم الآن')}',
                                sound: ref.read(meetingSoundProvider),
                                meeting: true,
                              );
                            }
                            showMessage(context, tx(next == MeetingState.live ? 'الميتنج بدأ الآن' : 'تم إنهاء الميتنج'));
                          },
                        ),
                      ],
                    ]),
                  ]),
                ),
              );
            },
          ),
        ),
    ]);
  }

  void _showAddMeeting(BuildContext context, WidgetRef ref, AppState s) {
    final title = TextEditingController();
    final room = TextEditingController();
    final duration = TextEditingController(text: '60');
    var courseId = s.courses.first.id;
    var branch = s.currentUser!.branch;
    var starts = DateTime.now().add(const Duration(hours: 1));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        title: AppText(tx('ميتنج جديد'), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: tx('العنوان'), controller: title),
          AppTextField(label: tx('اسم الغرفة (اختياري)'), controller: room, hint: 'CI-Team-Meeting'),
          DropdownButtonFormField<String>(
            initialValue: courseId,
            decoration: InputDecoration(labelText: tx('المادة')),
            items: s.courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name, style: const TextStyle(fontSize: 12)))).toList(),
            onChanged: (v) => setState(() => courseId = v ?? courseId),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Branch>(
            initialValue: branch,
            decoration: InputDecoration(labelText: tx('الفرع')),
            items: Branch.values.map((b) => DropdownMenuItem(value: b, child: AppText(b.label, style: const TextStyle(fontSize: 12)))).toList(),
            onChanged: (v) => setState(() => branch = v ?? branch),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: AppText(tx('الموعد'), style: const TextStyle(fontSize: 12)),
            subtitle: AppText('${AppConfig.date(starts)} · ${AppConfig.time(TimeOfDay.fromDateTime(starts))}', style: const TextStyle(fontSize: 12, color: AppColors.blue)),
            trailing: const Icon(Icons.access_time, size: 18),
            onTap: () async {
              final date = await showDatePicker(context: context, initialDate: starts, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
              if (date == null || !context.mounted) return;
              final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(starts));
              if (time == null) return;
              setState(() => starts = DateTime(date.year, date.month, date.day, time.hour, time.minute));
            },
          ),
          AppTextField(label: tx('المدة (دقيقة)'), controller: duration, keyboard: TextInputType.number),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: AppText(tx('إلغاء'))),
          FilledButton(
            onPressed: () {
              if (title.text.trim().isEmpty) return;
              final cleanRoom = room.text.trim().replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '');
              ref.read(appProvider.notifier).addMeeting(Meeting(
                id: newId(),
                title: title.text.trim(),
                courseId: courseId,
                doctorId: s.currentUser!.id,
                branch: branch,
                room: cleanRoom.isEmpty ? 'CI-${newId().substring(0, 8)}' : cleanRoom,
                startsAt: starts,
                durationMinutes: int.tryParse(duration.text) ?? 60,
              ));
              Navigator.pop(context);
              showMessage(context, tx('تم إنشاء الميتنج'));
            },
            child: AppText(tx('إنشاء')),
          ),
        ],
      )),
    );
  }
}

class MeetingRoomPage extends StatefulWidget {
  final Meeting meeting;

  const MeetingRoomPage({super.key, required this.meeting});

  @override
  State<MeetingRoomPage> createState() => _MeetingRoomPageState();
}

class _MeetingRoomPageState extends State<MeetingRoomPage> {
  final bool _embedded = _supportsEmbeddedContent();
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (_embedded) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => setState(() => _loading = false)))
        ..loadRequest(Uri.parse(widget.meeting.joinUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_embedded) {
      return Scaffold(
        appBar: AppBar(title: AppText(widget.meeting.title, style: const TextStyle(fontSize: 15))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.video_call_outlined, size: 52, color: AppColors.blue),
              const SizedBox(height: 18),
              const AppText('افتح الميتنج في المتصفح', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              AppText(widget.meeting.joinUrl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => _openExternally(widget.meeting.joinUrl),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const AppText('فتح في المتصفح'),
              ),
            ]),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: AppText(widget.meeting.title, style: const TextStyle(fontSize: 15))),
      body: Stack(children: [
        WebViewWidget(controller: _controller),
        if (_loading) const Center(child: CircularProgressIndicator()),
      ]),
    );
  }
}

class LecturesPage extends ConsumerWidget {
  const LecturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final isDoctor = user.role == AppRole.doctor;
    final videos = s.lectureVideos
        .where((v) => isDoctor || v.uploadedBy == user.id || user.role == AppRole.admin || user.role == AppRole.technical)
        .toList();

    return Column(children: [
      PageHeader(
        title: 'محاضرات الفيديو',
        subtitle: isDoctor ? 'ارفع محاضراتك وتابع نسبة مشاهدة كل طالب' : 'شاهد محاضرات الدكاترة وتتابع تقدمك',
        actions: [
          if (isDoctor)
            IconButton(
              tooltip: tx('رفع محاضرة'),
              icon: const Icon(Icons.add),
              onPressed: () => _showAddLecture(context, ref, s),
            ),
        ],
      ),
      if (videos.isEmpty)
        const Expanded(child: EmptyView(title: 'لا توجد محاضرات', message: 'ستظهر هنا فيديوهات الدكاترة', icon: Icons.video_library_outlined))
      else
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final v = videos[i];
              final course = s.courses.firstWhere((c) => c.id == v.courseId, orElse: () => s.courses.first);
              final progress = s.videoProgress
                  .where((p) => p.videoId == v.id && p.studentId == user.id)
                  .cast<VideoProgress?>()
                  .firstOrNull;
              final percent = progress?.percent(v) ?? 0;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.doctor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.play_circle_outline, color: AppColors.doctor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        AppText(v.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        AppText('${tx(course.name)} · ${tx(v.description)}', style: const TextStyle(fontSize: 11, color: AppColors.muted), maxLines: 2),
                      ])),
                    ]),
                    const SizedBox(height: 12),
                    if (!isDoctor) ...[
                      LinearProgressIndicator(value: percent, minHeight: 7, borderRadius: BorderRadius.circular(6)),
                      const SizedBox(height: 6),
                      Row(children: [
                        AppText('${tx('نسبة المشاهدة')}: ${(percent * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        const Spacer(),
                        if (progress != null) AppText(progress.watchedLabel, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      ]),
                      const SizedBox(height: 10),
                    ],
                    Row(children: [
                      Expanded(child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => VideoPlayerPage(video: v, readOnly: isDoctor))),
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: AppText(isDoctor ? tx('معاينة الفيديو') : tx('مشاهدة المحاضرة')),
                      )),
                      if (isDoctor) ...[
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StudentProgressPage(video: v))),
                          icon: const Icon(Icons.analytics_outlined, size: 18),
                          label: AppText(tx('متابعة الطلاب')),
                        )),
                      ],
                    ]),
                  ]),
                ),
              );
            },
          ),
        ),
    ]);
  }

  void _showAddLecture(BuildContext context, WidgetRef ref, AppState s) {
    final title = TextEditingController();
    final description = TextEditingController();
    final url = TextEditingController();
    final duration = TextEditingController(text: '30');
    var courseId = s.courses.first.id;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        title: AppText(tx('محاضرة فيديو جديدة'), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: tx('العنوان'), controller: title),
          AppTextField(label: tx('الوصف'), controller: description),
          AppTextField(label: tx('رابط الفيديو (MP4)'), controller: url, hint: 'https://.../lecture.mp4'),
          DropdownButtonFormField<String>(
            initialValue: courseId,
            decoration: InputDecoration(labelText: tx('المادة')),
            items: s.courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name, style: const TextStyle(fontSize: 12)))).toList(),
            onChanged: (v) => setState(() => courseId = v ?? courseId),
          ),
          const SizedBox(height: 12),
          AppTextField(label: tx('المدة (دقيقة)'), controller: duration, keyboard: TextInputType.number),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: AppText(tx('إلغاء'))),
          FilledButton(
            onPressed: () {
              if (title.text.trim().isEmpty || url.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).addLecture(LectureVideo(
                id: newId(),
                courseId: courseId,
                title: title.text.trim(),
                description: description.text.trim(),
                videoUrl: url.text.trim(),
                uploadedBy: s.currentUser!.id,
                uploadedAt: DateTime.now(),
                durationSeconds: (int.tryParse(duration.text) ?? 30) * 60,
              ));
              Navigator.pop(context);
              showMessage(context, tx('تم رفع المحاضرة'));
            },
            child: AppText(tx('رفع')),
          ),
        ],
      )),
    );
  }
}

class VideoPlayerPage extends ConsumerStatefulWidget {
  final LectureVideo video;
  final bool readOnly;

  const VideoPlayerPage({super.key, required this.video, this.readOnly = false});

  @override
  ConsumerState<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends ConsumerState<VideoPlayerPage> {
  final bool _embedded = _supportsEmbeddedContent();
  VideoPlayerController? _controller;
  int _lastSaved = 0;
  int _lastWall = 0;
  double _speed = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (!_embedded) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl));
    _controller = controller;
    controller.initialize().then((_) {
      if (!mounted) return;
      final existing = ref.read(appProvider).videoProgress
          .where((p) => p.videoId == widget.video.id && p.studentId == ref.read(appProvider).currentUser!.id)
          .cast<VideoProgress?>()
          .firstOrNull;
      final start = Duration(seconds: existing?.lastPositionSeconds ?? 0);
      if (start.inSeconds > 5 && start < controller.value.duration) {
        controller.seekTo(start);
      }
      _lastSaved = start.inSeconds;
      _lastWall = DateTime.now().millisecondsSinceEpoch;
      setState(() {});
      controller.play();
    }).catchError((Object e) {
      if (mounted) setState(() => _error = e.toString());
    });
    controller.addListener(_onTick);
  }

  void _onTick() {
    final controller = _controller;
    if (!mounted || controller == null || !controller.value.isInitialized || widget.readOnly) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final realDelta = _lastWall == 0 ? 0 : ((now - _lastWall) / 1000).round();
    _lastWall = now;
    final seconds = controller.value.position.inSeconds;
    if (controller.value.isPlaying && seconds - _lastSaved >= 2) {
      ref.read(appProvider.notifier).recordVideoWatch(
            widget.video.id,
            fromSeconds: _lastSaved,
            toSeconds: seconds,
            realSeconds: realDelta,
            playbackRate: _speed,
            completed: controller.value.duration.inSeconds > 0 && seconds >= controller.value.duration.inSeconds - 2,
          );
      _lastSaved = seconds;
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) {
      if (!widget.readOnly && controller.value.isInitialized) {
        final realDelta = _lastWall == 0 ? 0 : ((DateTime.now().millisecondsSinceEpoch - _lastWall) / 1000).round();
        ref.read(appProvider.notifier).recordVideoWatch(
              widget.video.id,
              fromSeconds: _lastSaved,
              toSeconds: controller.value.position.inSeconds,
              realSeconds: realDelta,
              playbackRate: _speed,
              completed: controller.value.duration.inSeconds > 0 &&
                  controller.value.position.inSeconds >= controller.value.duration.inSeconds - 2,
            );
      }
      controller.removeListener(_onTick);
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(appProvider).videoProgress
        .where((p) => p.videoId == widget.video.id && p.studentId == ref.read(appProvider).currentUser!.id)
        .cast<VideoProgress?>()
        .firstOrNull;
    final percent = progress?.percent(widget.video) ?? 0;

    if (!_embedded || _error != null) {
      return Scaffold(
        appBar: AppBar(title: AppText(widget.video.title, style: const TextStyle(fontSize: 15))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.play_circle_outline, size: 52, color: AppColors.blue),
              const SizedBox(height: 18),
              const AppText('افتح الفيديو في المتصفح', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              AppText(widget.video.videoUrl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
              if (_error != null) ...[
                const SizedBox(height: 8),
                AppText('${tx('تعذر تشغيل الفيديو')}: $_error', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.danger)),
              ],
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => _openExternally(widget.video.videoUrl),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const AppText('فتح في المتصفح'),
              ),
            ]),
          ),
        ),
      );
    }

    final controller = _controller!;
    return Scaffold(
      appBar: AppBar(title: AppText(widget.video.title, style: const TextStyle(fontSize: 15))),
      body: Column(children: [
        if (!controller.value.isInitialized)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else ...[
          AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller)),
          VideoProgressIndicator(controller, allowScrubbing: true, colors: VideoProgressColors(playedColor: AppColors.blue, bufferedColor: AppColors.border, backgroundColor: AppColors.surface)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                IconButton(
                  onPressed: () => controller.value.isPlaying ? controller.pause() : controller.play(),
                  icon: Icon(controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
                ),
                Expanded(child: LinearProgressIndicator(value: percent, minHeight: 8, borderRadius: BorderRadius.circular(6))),
                const SizedBox(width: 10),
                AppText('${(percent * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const AppText('السرعة: ', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                DropdownButton<double>(
                  value: _speed,
                  items: const [0.75, 1.0, 1.25, 1.5, 2.0]
                      .map((value) => DropdownMenuItem<double>(value: value, child: AppText('${value}x', style: const TextStyle(fontSize: 11))))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _speed = value);
                    controller.setPlaybackSpeed(value);
                  },
                ),
              ]),
              const SizedBox(height: 8),
              AppText(
                '${tx('تمت المشاهدة')}: ${progress?.watchedLabel ?? '00:00'} / ${_durationLabel(widget.video.durationSeconds)} · ${tx('استماع فعلي')}: ${progress?.actualLabel ?? '00:00'}',
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  String _durationLabel(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class StudentProgressPage extends ConsumerWidget {
  final LectureVideo video;

  const StudentProgressPage({super.key, required this.video});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final students = s.users.where((u) => u.role == AppRole.student).toList();
    final rows = students.map((student) {
      final progress = s.videoProgress
          .where((p) => p.videoId == video.id && p.studentId == student.id)
          .cast<VideoProgress?>()
          .firstOrNull;
      return (student: student, progress: progress, percent: progress?.percent(video) ?? 0);
    }).toList()..sort((a, b) => b.percent.compareTo(a.percent));

    return Scaffold(
      appBar: AppBar(title: AppText(tx('متابعة المشاهدة'), style: const TextStyle(fontSize: 15))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            const Icon(Icons.play_circle_outline, color: AppColors.doctor),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppText(video.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              AppText('${tx('المدة')}: ${_duration(video.durationSeconds)}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ])),
          ]))),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final row = rows[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: AppText(row.student.initials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                  title: AppText(userName(row.student), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      LinearProgressIndicator(value: row.percent, minHeight: 6, borderRadius: BorderRadius.circular(6)),
                      const SizedBox(height: 4),
                      AppText(
                        'محتوى تمت مشاهدته: ${row.progress?.watchedLabel ?? '00:00'} (${(row.percent * 100).toStringAsFixed(0)}%) · استماع فعلي: ${row.progress?.actualLabel ?? '00:00'}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                      ),
                    ]),
                  ),
                  trailing: row.percent >= 0.95
                      ? const Icon(Icons.check_circle, color: AppColors.success)
                      : Icon(Icons.schedule_outlined, color: AppColors.muted),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  String _duration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
