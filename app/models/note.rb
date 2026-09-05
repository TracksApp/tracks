class Note < ApplicationRecord
  belongs_to :user
  belongs_to :project

  scope :with_body, lambda { |terms| where("body " + Common.like_operator + " ?", terms) }

  validate :project_belongs_to_user

  def project_belongs_to_user
    return if user.nil?

    unless Project.exists?(id: project_id, user_id: user_id)
      errors.add(:project, "is not associated with this user")
    end
  end
end
