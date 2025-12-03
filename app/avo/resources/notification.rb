class Avo::Resources::Notification < Avo::BaseResource
  self.model_class = Noticed::Notification
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
  end
end
