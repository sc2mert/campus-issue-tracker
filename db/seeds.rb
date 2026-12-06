puts "Seeding Campus Issue Tracker database..."

admin = User.find_or_create_by!(email: "admin@ipt.pt") do |u|
  u.name = "Dr. Helena Ferreira"
  u.department = "Campus Facilities Management"
  u.role = :admin
  u.password = "password123"
end

dispatcher = User.find_or_create_by!(email: "dispatcher@ipt.pt") do |u|
  u.name = "Carlos Mendes"
  u.department = "Operations Desk"
  u.role = :dispatcher
  u.password = "password123"
end

maintenance_one = User.find_or_create_by!(email: "maintenance@ipt.pt") do |u|
  u.name = "Tiago Oliveira"
  u.department = "Electrical & HVAC Maintenance"
  u.role = :maintenance
  u.password = "password123"
end

maintenance_two = User.find_or_create_by!(email: "maintenance2@ipt.pt") do |u|
  u.name = "Rui Costa"
  u.department = "IT & Classroom Support"
  u.role = :maintenance
  u.password = "password123"
end

member_one = User.find_or_create_by!(email: "member@ipt.pt") do |u|
  u.name = "Sofia Martins"
  u.department = "Informatics Engineering"
  u.role = :member
  u.password = "password123"
end

member_two = User.find_or_create_by!(email: "student@ipt.pt") do |u|
  u.name = "Miguel Alves"
  u.department = "Electrical Engineering"
  u.role = :member
  u.password = "password123"
end

buildings_data = [
  {
    code: "A",
    name: "Building A - Central Administration & Lecture Halls",
    description: "Main academic reception, administrative offices, and ground-floor auditoriums.",
    latitude: 39.600150,
    longitude: -8.389520
  },
  {
    code: "B",
    name: "Building B - Engineering & Computer Labs",
    description: "Informatics, IoT, and electronics teaching laboratories.",
    latitude: 39.600620,
    longitude: -8.388740
  },
  {
    code: "H",
    name: "Building H - Informatics & Research Wing",
    description: "MSc classrooms, faculty offices, and Ci2 research workspaces.",
    latitude: 39.599780,
    longitude: -8.388620
  },
  {
    code: "LIB",
    name: "Central Library",
    description: "Study rooms, digital archive terminals, and silent reading halls.",
    latitude: 39.600410,
    longitude: -8.390310
  },
  {
    code: "CAF",
    name: "Campus Cafeteria & Student Lounge",
    description: "Dining hall, terrace, and student common area.",
    latitude: 39.599560,
    longitude: -8.390050
  },
  {
    code: "EXT",
    name: "Outdoor Campus & Parking",
    description: "Walkways, bicycle racks, outdoor lighting, and student parking lots.",
    latitude: 39.600950,
    longitude: -8.389680
  }
]

buildings = buildings_data.each_with_object({}) do |attrs, map|
  building = Building.find_or_create_by!(code: attrs[:code]) do |b|
    b.name = attrs[:name]
    b.description = attrs[:description]
    b.latitude = attrs[:latitude]
    b.longitude = attrs[:longitude]
  end
  map[building.code] = building
end

issues_data = [
  {
    title: "Air conditioning unit leaking in Lab B.1.04",
    description: "Water is dripping onto the floor near the back row workstations whenever the HVAC runs above medium fan speed.",
    location: "Lab B.1.04",
    category: "maintenance",
    priority: "high",
    status: "in_progress",
    building: buildings["B"],
    reporter: member_one,
    assignee: maintenance_one,
    latitude: 39.600645,
    longitude: -8.388710,
    scheduled_for: 1.day.from_now.to_date,
    created_at: 3.days.ago
  },
  {
    title: "HDMI projector signal drops in Auditorium A.0.01",
    description: "The ceiling projector flickers and loses HDMI sync every 10 minutes during afternoon lectures.",
    location: "Auditorium A.0.01",
    category: "it",
    priority: "critical",
    status: "open",
    building: buildings["A"],
    reporter: member_two,
    assignee: nil,
    latitude: 39.600170,
    longitude: -8.389500,
    created_at: 1.day.ago
  },
  {
    title: "Broken handrail on second-floor stairwell",
    description: "The wall bracket on the east staircase handrail has come loose and shifts under pressure.",
    location: "East Stairwell, 2nd Floor",
    category: "safety",
    priority: "critical",
    status: "in_progress",
    building: buildings["H"],
    reporter: member_one,
    assignee: maintenance_one,
    latitude: 39.599810,
    longitude: -8.388590,
    scheduled_for: Date.current,
    created_at: 2.days.ago
  },
  {
    title: "Eduroam Wi-Fi dead zone in Library silent study wing",
    description: "Laptops disconnect repeatedly from Eduroam on the north side of the upper reading hall.",
    location: "Upper Reading Hall (North)",
    category: "it",
    priority: "medium",
    status: "open",
    building: buildings["LIB"],
    reporter: member_two,
    assignee: maintenance_two,
    latitude: 39.600430,
    longitude: -8.390290,
    scheduled_for: 2.days.from_now.to_date,
    created_at: 4.days.ago
  },
  {
    title: "Exterior pathway floodlight out near North Parking",
    description: "Two consecutive LED lamp posts along the pedestrian walkway to Building B remain off after dusk.",
    location: "North Walkway & Parking Lot",
    category: "safety",
    priority: "high",
    status: "open",
    building: buildings["EXT"],
    reporter: member_one,
    assignee: nil,
    latitude: 39.600920,
    longitude: -8.389640,
    created_at: 2.days.ago
  },
  {
    title: "Restroom soap dispenser detached in Cafeteria",
    description: "The wall-mounted dispenser near the entrance sinks is loose and leaking soap onto the counter.",
    location: "Ground Floor Restroom",
    category: "cleaning",
    priority: "low",
    status: "resolved",
    building: buildings["CAF"],
    reporter: member_two,
    assignee: maintenance_one,
    latitude: 39.599580,
    longitude: -8.390020,
    created_at: 6.days.ago,
    resolved_at: 4.days.ago
  },
  {
    title: "Card reader not unlocking Lab H.2.08 after 19:00",
    description: "Authorized MSc students receive a red error LED when tapping valid campus ID cards after evening hours.",
    location: "Lab H.2.08 Entrance",
    category: "security",
    priority: "high",
    status: "open",
    building: buildings["H"],
    reporter: member_one,
    assignee: nil,
    latitude: 39.599760,
    longitude: -8.388660,
    created_at: 18.hours.ago
  },
  {
    title: "Power strip sparking under workbench 4 in IoT Lab",
    description: "Outlet strip near the soldering station shows burn marks and tripped the bench breaker twice.",
    location: "IoT Lab B.2.03 - Bench 4",
    category: "safety",
    priority: "critical",
    status: "resolved",
    building: buildings["B"],
    reporter: dispatcher,
    assignee: maintenance_one,
    latitude: 39.600600,
    longitude: -8.388780,
    created_at: 10.days.ago,
    resolved_at: 9.days.ago
  },
  {
    title: "Sliding entrance door sensor delayed in Library",
    description: "Automatic glass doors hesitate 4-5 seconds before opening when approaching from outside.",
    location: "Main Entrance Vestibule",
    category: "maintenance",
    priority: "medium",
    status: "closed",
    building: buildings["LIB"],
    reporter: member_one,
    assignee: maintenance_one,
    latitude: 39.600390,
    longitude: -8.390340,
    created_at: 14.days.ago,
    resolved_at: 11.days.ago
  },
  {
    title: "Printer queue jammed on 1st floor Student Copy Point",
    description: "Networked multifunction printer displays paper feed sensor jam error despite empty tray.",
    location: "Copy Point A.1.12",
    category: "it",
    priority: "low",
    status: "resolved",
    building: buildings["A"],
    reporter: member_two,
    assignee: maintenance_two,
    latitude: 39.600130,
    longitude: -8.389550,
    created_at: 8.days.ago,
    resolved_at: 7.days.ago
  },
  {
    title: "Overflowing recycling bins behind Cafeteria terrace",
    description: "Paper and plastic containers are full after the morning break and wind is scattering debris.",
    location: "Terrace Waste Station",
    category: "cleaning",
    priority: "medium",
    status: "open",
    building: buildings["CAF"],
    reporter: member_one,
    assignee: nil,
    latitude: 39.599540,
    longitude: -8.390090,
    created_at: 10.hours.ago
  },
  {
    title: "Bicycle rack anchor bolts loose near Building B",
    description: "Two U-rack frames tilt sideways because floor anchor bolts have backed out of the concrete.",
    location: "South Bike Shelter",
    category: "other",
    priority: "medium",
    status: "in_progress",
    building: buildings["EXT"],
    reporter: member_two,
    assignee: maintenance_one,
    latitude: 39.600880,
    longitude: -8.389710,
    scheduled_for: 3.days.from_now.to_date,
    created_at: 5.days.ago
  }
]

created_issues = issues_data.map do |attrs|
  issue = Issue.find_or_initialize_by(title: attrs[:title])
  if issue.new_record?
    issue.assign_attributes(attrs)
    issue.save!
    issue.update_columns(
      created_at: attrs[:created_at],
      resolved_at: attrs[:resolved_at]
    )
  end
  issue
end

if created_issues[0].comments.empty?
  Comment.create!(
    issue: created_issues[0],
    user: dispatcher,
    body: "Assigned to HVAC maintenance team for condensate drain inspection."
  )
  Comment.create!(
    issue: created_issues[0],
    user: maintenance_one,
    internal: true,
    body: "Checked drain pan; replacement PVC elbow ordered from facilities stockroom."
  )
end

if created_issues[1].comments.empty?
  Comment.create!(
    issue: created_issues[1],
    user: member_one,
    body: "Confirmed during the 14:00 Software Engineering lecture as well."
  )
end

if created_issues[2].comments.empty?
  Comment.create!(
    issue: created_issues[2],
    user: admin,
    internal: true,
    body: "Temporary warning tape placed until masonry anchors are re-drilled."
  )
end

upvote_pairs = [
  [created_issues[0], member_two],
  [created_issues[0], dispatcher],
  [created_issues[1], member_one],
  [created_issues[1], dispatcher],
  [created_issues[1], maintenance_two],
  [created_issues[2], member_two],
  [created_issues[4], member_two],
  [created_issues[6], member_two]
]

upvote_pairs.each do |issue, user|
  IssueUpvote.find_or_create_by!(issue: issue, user: user)
end

puts "Seed complete: #{User.count} users, #{Building.count} buildings, #{Issue.count} issues."
