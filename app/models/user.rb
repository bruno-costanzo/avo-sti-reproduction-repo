class User < ApplicationRecord
  has_many :notifications, as: :recipient, class_name: "Noticed::Notification"
end
