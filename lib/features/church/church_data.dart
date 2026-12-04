class ServiceItem {
  const ServiceItem(this.activity, this.facilitator);

  final String activity;
  final String facilitator;
}

class ServiceBlock {
  const ServiceBlock({
    required this.title,
    required this.time,
    required this.items,
  });

  final String title;
  final String time;
  final List<ServiceItem> items;
}

class SabbathProgram {
  const SabbathProgram({
    required this.date,
    required this.theme,
    required this.scripture,
    required this.speaker,
    required this.venue,
    required this.blocks,
    required this.additionalDetails,
    this.occasion,
  });

  final DateTime date;
  final String theme;
  final String scripture;
  final String speaker;
  final String venue;
  final String? occasion;
  final List<ServiceBlock> blocks;
  final List<String> additionalDetails;
}

const _sabbathSchool = ServiceBlock(
  title: 'Sabbath School',
  time: '7:45am–9:45am',
  items: [
    ServiceItem(
      'Morning Manna / Quiet Hour',
      'Prayer Ministry / Sis. Betty Okong’o',
    ),
    ServiceItem('Song Service', 'Choristers'),
    ServiceItem('Mission Reading', 'Bro. Layelle Otieno'),
    ServiceItem('Welcome to Sabbath School', 'Sis. Betty Okong’o / Choristers'),
    ServiceItem('Church At Study', 'Lesson Teachers / Online Panelists'),
    ServiceItem(
      'Closing Remarks / Song / Prayer',
      'Sis. Betty Okong’o / Choristers',
    ),
    ServiceItem('Special Thought', 'Departmental Representative'),
    ServiceItem('Announcements', 'Eld. Daniel Matoke'),
  ],
);

const _divineService = ServiceBlock(
  title: 'Divine Service',
  time: '9:45am–11:45am',
  items: [
    ServiceItem('Worship Through Music', 'Choristers'),
    ServiceItem('Doxology', 'Choristers / Pr. Melak A. Tsegaw'),
    ServiceItem('Welcome & Introduction', 'Eld. Jeremiah Siage'),
    ServiceItem('Prayer Session', 'Eld. Kennedy M. Bosire'),
    ServiceItem('Tithes & Offerings', 'TOB Promotion / Eld. Michael Orata'),
    ServiceItem('Children’s Sermon', 'Tr. Megyn Dacha'),
    ServiceItem('Scripture Reading (Psalm 63:3)', 'Sis. Marrein Ochola'),
    ServiceItem('Opening Song', 'Choristers'),
    ServiceItem('Special Item', 'Choristers'),
    ServiceItem('Sermon', 'Pr. Melak A. Tsegaw'),
    ServiceItem('Closing Song', 'Choristers'),
    ServiceItem('Benediction', 'Pr. Melak A. Tsegaw'),
    ServiceItem('Prayer Session / Worship in Music', 'Pastorate / Choristers'),
    ServiceItem('Closing Remarks / Postlude', 'Eld. Joash Aluoch'),
  ],
);

const _serviceDetails = [
  'Online Panelists: Sis. Cecilia Chomba, Bro. Patrick Ng’ethe, Bro. Sharf Mbani',
  'Music Team: Yvonne Abungu, Maureen Ademba, Dennis Odhiambo, Eld. Jared Murioki',
  'Pianist: Bro. Nathan Otieno',
  'Officers on Duty — Head Elder: Eld. Joash Aluoch; Order and Visitation: Eld. Daniel Matoke',
  'Deacon: Bro. Reynard Odipo; Deaconesses: Sis. Evelyn Monari and Sis. Faith Chabari',
];

SabbathProgram? sabbathProgramFor(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final isNovember28 = day == DateTime(2026, 11, 28);
  final isDecemberSabbath =
      day.year == 2026 && day.month == 12 && day.weekday == DateTime.saturday;
  if (!isNovember28 && !isDecemberSabbath) {
    return null;
  }

  final occasion = switch ((day.month, day.day)) {
    (11, 28) => 'Holy Communion Sabbath',
    (12, 5) => 'Worship at Fountain of Hope Sabbath School',
    (12, 19) => 'Children’s Ministry Graduation',
    _ => null,
  };

  return SabbathProgram(
    date: day,
    theme: 'Love Beyond Measure',
    scripture: 'Psalm 63:3',
    speaker: 'Pr. Melak A. Tsegaw',
    venue: day.day == 5
        ? 'Fountain of Hope Sabbath School, Runda'
        : 'Nairobi Central SDA Church',
    occasion: occasion,
    blocks: const [_sabbathSchool, _divineService],
    additionalDetails: _serviceDetails,
  );
}

class BulletinSection {
  const BulletinSection({required this.title, required this.body});

  final String title;
  final String body;
}

class BulletinIssue {
  const BulletinIssue({
    required this.date,
    required this.theme,
    required this.scripture,
    required this.sections,
  });

  final DateTime date;
  final String theme;
  final String scripture;
  final List<BulletinSection> sections;
}

final decemberBulletin = BulletinIssue(
  date: DateTime(2026, 11, 28),
  theme: 'Love Beyond Measure',
  scripture: 'Psalm 63:3',
  sections: const [
    BulletinSection(
      title: 'Church programs',
      body: 'Holy Communion Sabbath was held on 28 November. The Stewardship Week of Prayer runs from 29 November through 5 December, with Pr. Melak Tsegaw.',
    ),
    BulletinSection(
      title: 'Baptismal and post-baptismal classes',
      body: 'Baptismal class: General Preparation Room, facilitated by Elders Robert Arunga and Benson Ateng’, and Bro. Cowan Chuchu. Post-baptismal class: Basement Two, facilitated by Elders John Ombengi and Elias Ayiemba.',
    ),
    BulletinSection(
      title: 'Worship at Fountain of Hope Sabbath School',
      body: 'On 5 December the church will worship at the new Sabbath School venue in Runda, near Two Rivers Mall. Parking is available at Mamlaka Hill Chapel on the Northern Bypass. Members are invited to bring a special mission offering toward purchase of the land.',
    ),
    BulletinSection(
      title: 'Treasures of the Bible',
      body: 'Children aged 4–19 are invited to the program running 7–12 December. The participant cost is KES 1,200; support is available for visiting children and those who need assistance.',
    ),
    BulletinSection(
      title: 'ASI–EKUC Annual Convention',
      body: 'The convention runs 3–5 December at LMS Guest House, Nairobi. Registration is KES 3,500 per participant.',
    ),
    BulletinSection(
      title: 'Voice of Prophecy',
      body: 'Track lessons in Family Life, Bible Study Guides, Health, and Prophecy are available at the desk by the entrance to the main sanctuary.',
    ),
    BulletinSection(
      title: 'Church communication channel',
      body: 'Members can subscribe to the church WhatsApp channel through the link shared by the church to receive program updates.',
    ),
    BulletinSection(
      title: 'Literature for sale',
      body: 'The Mountain Within by Herta Von Stiegel — KES 1,500. The Making of a Judge by Justice Asenath Ongeri — KES 2,000. Copies are available from the Church Administrator on weekdays.',
    ),
    BulletinSection(
      title: 'Church furniture',
      body: 'Please return furniture taken outside to the basement and old sanctuary after use, and take care of the pews and kneelers.',
    ),
    BulletinSection(
      title: 'Church clerk’s desk',
      body: 'Members planning a wedding should notify the Church Clerk at least three months ahead. Please also collect any pending baby dedication or baptism certificates.',
    ),
    BulletinSection(
      title: 'Membership transfers',
      body: 'The bulletin records the first reading of five transfers into Nairobi Central and eight transfers out. Contact the Church Clerk for details.',
    ),
    BulletinSection(
      title: 'Tithes and offerings',
      body: 'Giving options include cash or cheque, mobile money, and bank transfer. See the Give section for the app’s current giving information.',
    ),
    BulletinSection(
      title: 'Church calendar',
      body: '5 December: Fountain of Hope Sabbath School worship and the close of Stewardship Week of Prayer. 7–12 December: Treasures of the Bible. 19 December: Children’s Ministry Graduation.',
    ),
    BulletinSection(
      title: 'Quarter Four theme',
      body: 'Focused on the Mission — Matthew 28:19–20. The church is called to live intentionally with a mission-centered mindset.',
    ),
    BulletinSection(
      title: 'Faithful witness until the end',
      body: 'Revelation 14:12 calls God’s people to patient endurance, obedience, and faith in Jesus.',
    ),
  ],
);
