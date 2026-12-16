require "test_helper"

class ProjectsHelperTest < ActionView::TestCase
  include ApplicationHelper
  include ProjectsHelper

  setup do
    @previous_project = projects(:timemachine)
    @next_project = projects(:moremoney)
    @previous_project.name = "<b>Previous</b>"
    @next_project.name = "<i>Next</i>"
  end

  test "desktop project navigation escapes project names" do
    links = Nokogiri::HTML.fragment(project_next_prev).css("#project-next-prev a")

    assert_equal ["« <b>Previous</b>", "<i>Next</i> »"], links.map(&:text)
    assert_empty links.css("b, i")
  end

  test "mobile project navigation escapes project names" do
    links = Nokogiri::HTML.fragment(project_next_prev_mobile).css(".next-prev-project a")

    assert_equal ["<b>Previous</b>", "<i>Next</i>"], links.map(&:text)
    assert_empty links.css("b, i")
  end
end
