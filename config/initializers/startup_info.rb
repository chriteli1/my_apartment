Rails.application.config.after_initialize do
  next unless defined?(Rails::Console) || defined?(Rails::Server)

  database = ActiveRecord::Base.configurations.configs_for(
    env_name: Rails.env,
    name: "primary"
  ).database

  puts "=> Environment: #{Rails.env} | Database: #{database}"
end
