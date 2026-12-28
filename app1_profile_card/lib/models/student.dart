class Student {
  const Student({
    required this.fullName,
    required this.matricNumber,
    required this.department,
    required this.level,
    required this.bio,
    required this.email,
    required this.phone,
    required this.github,
  });

  final String fullName;
  final String matricNumber;
  final String department;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String github;
}

const student = Student(
  fullName: 'Oyawoye Henry Ayomikun',
  matricNumber: '24/10MSC022',
  department: 'Computer Science',
  level: '300 Level',
  bio:
      '300 level Computer Science student at Thomas Adewumi University. '
      'Learning to build mobile apps with Flutter.',
  email: 'oyawoye.henry@st.tau.edu.ng',
  phone: '07026836112',
  github: 'starboy7-khenroy',
);
