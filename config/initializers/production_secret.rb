if Rails.env.production?
  if ENV.key?('SECRET_KEY_BASE_DUMMY')
    raise ArgumentError, 'Unset SECRET_KEY_BASE_DUMMY in production and configure a private SECRET_KEY_BASE.'
  end

  setup_error = 'Configure a private production secret using SECRET_KEY_BASE, Rails credentials, ' \
                'or secret_token in config/site.yml. Generate a key with bin/rails secret.'

  begin
    production_secret = Rails.application.secret_key_base
  rescue ArgumentError
    raise ArgumentError, setup_error
  end

  unless production_secret.is_a?(String) && production_secret.present? &&
         !%w[secret change-me].include?(production_secret.strip)
    raise ArgumentError, setup_error
  end
end
