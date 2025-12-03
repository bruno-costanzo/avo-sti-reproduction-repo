# Avo STI + Polymorphic Association Bug Reproduction

This repository demonstrates a bug in [Avo](https://avohq.io/) when using Single Table Inheritance (STI) combined with polymorphic associations.

## The Problem

When you have:

1. **A polymorphic association** - The `noticed` gem uses a polymorphic `recipient` association on `Noticed::Notification`
2. **STI models** - `User` is the base class, with `Admin` and `Viewer` as STI subclasses
3. **An Avo resource with `has_many`** - The `Admin` resource defines `field :notifications, as: :has_many`

Accessing the Admin show page in Avo raises the following error:

```
undefined method 'new' for nil

Extracted source (around line #98):

def has_reflection_and_is_read_only
  if @reflection.present? && @reflection.active_record.name && @reflection.name
    resource = Avo.resource_manager.get_resource_by_model_class(@reflection.active_record.name).new(...)
    ...
```

### Root Cause

The issue is in Avo's reflection handling. When resolving the `has_many :notifications` field:

- `@reflection.active_record.name` returns `"User"` (the parent STI class where the association is defined)
- Avo tries to find a resource for `User`, but only `Admin` and `Viewer` resources exist
- `get_resource_by_model_class("User")` returns `nil`
- Calling `.new` on `nil` raises the error

### Expected Behavior

Avo should resolve the resource using the actual model class (`Admin`) rather than the class where the association is defined (`User`).

## Model Structure

```ruby
class User < ApplicationRecord
  has_many :notifications, as: :recipient, class_name: "Noticed::Notification"
end

class Admin < User
end

class Viewer < User
end
```

## Workaround

Redefining the association in each STI subclass resolves the issue, but this is not optimal when you have many STI subclasses:

```ruby
class Admin < User
  has_many :notifications, as: :recipient, class_name: "Noticed::Notification"
end
```

## Setup

### Requirements

- Ruby 3.4.5
- SQLite3

### Installation

```bash
bin/setup
```

This will:
1. Install gem dependencies
2. Prepare the database
3. Seed the database with sample data (Admin, Viewer, and Notifications)
4. Start the development server

### Manual Setup

If you prefer to set up manually:

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

## Reproducing the Bug

1. Start the server with `bin/dev` or `bin/rails server`
2. Navigate to `http://localhost:3000/avo`
3. Click on "Admins" in the sidebar
4. Click on any Admin record to view its show page
5. Observe the error: `undefined method 'new' for nil`

## Related Files

| File | Description |
|------|-------------|
| `app/models/user.rb` | Base STI class with polymorphic `has_many :notifications` |
| `app/models/admin.rb` | STI subclass of User |
| `app/models/viewer.rb` | STI subclass of User |
| `app/avo/resources/admin.rb` | Avo resource with `has_many :notifications` field |
| `app/avo/resources/notification.rb` | Avo resource for `Noticed::Notification` |

## Environment

- Rails 8.1.1
- Avo >= 3.17
- Noticed ~> 2.9
- Ruby 3.4.5
