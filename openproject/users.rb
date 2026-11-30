# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Gives OpenProject the demo users of the Keycloak realm, with the same login
# and password, and makes them members of the demo projects. OpenProject's
# Community edition has no single sign-on, so this keeps one set of accounts.
# Runs with `rails runner users.rb realm.json password`.

require "json"

realm = JSON.parse(File.read(ARGV.fetch(0)))
password = ARGV.fetch(1)
admin = User.find_by!(login: "admin")

# The demo project, and the two the Launchpad tiles open a new request in.
projects = [
  ["frankendesk", "La Frankendesk", "Work of the digital policy unit."],
  ["it-support", "IT support", "Ask the workplace team for help."],
  ["travel-desk", "Travel desk", "Book work trips. Trains come first for trips under six hours."]
].map do |identifier, name, description|
  project = Project.find_by(identifier:) || Project.create!(
    name:, identifier:, description:, workspace_type: "project", public: true
  )
  project.enabled_module_names = %w[work_package_tracking gantt calendar_view]
  project.save!
  Type.where(name: %w[Task Milestone]).find_each do |type|
    ProjectType.find_or_create_by!(project:, type:) { |link| link.variant = type.default_variant }
  end
  project
end
project = projects.first
role = ProjectRole.find_by!(name: "Member")

realm.fetch("users").each do |person|
  user = User.find_by(login: person.fetch("username")) || User.new(login: person.fetch("username"))
  user.firstname = person.fetch("firstName")
  user.lastname = person.fetch("lastName").presence || person.fetch("firstName")
  user.mail = person.fetch("email")
  user.language = "en"
  user.status = :active
  user.force_password_change = false
  user.password = password
  user.password_confirmation = password
  user.save!
  projects.each do |each_project|
    next if Member.exists?(project: each_project, principal: user)

    Member.create!(project: each_project, principal: user, roles: [role])
  end
end

[
  ["Draft the position paper on open standards", "Task"],
  ["Run the interoperability survey 2026", "Task"],
  ["Roadmap 2027 agreed", "Milestone"]
].each do |subject, type_name|
  next if WorkPackage.exists?(project:, subject:)

  WorkPackages::CreateService.new(user: admin).call(
    project:, subject:, type: Type.find_by!(name: type_name)
  ).on_failure { |result| raise result.errors.full_messages.join(", ") }
end
puts "OpenProject: #{realm.fetch('users').size} demo users in #{projects.map(&:identifier).join(', ')}"
