require 'test_helper'

class DataControllerTest < ActionController::TestCase

  def setup
  end

  def test_csv_export_completes_without_error
    login_as :admin_user
    get :csv_notes
  end

  def test_yml_export_comleted_without_error
    login_as :admin_user
    get :yaml_export
  end

  def test_csv_upload_is_private_and_can_only_be_imported_once_by_its_owner
    upload_name = "csv-import-#{SecureRandom.hex(8)}.html"
    public_path = Rails.root.join('public', 'uploads', 'csv', upload_name)
    staged_path = nil

    Tempfile.create(['csv-import', '.csv']) do |file|
      file.write("name,description\nPrivate import,Imported description\n")
      file.rewind
      upload = Rack::Test::UploadedFile.new(file.path, 'text/csv', true, original_filename: upload_name)

      login_as :other_user
      post :csv_map, params: { file: upload, import_to: 'projects' }
      assert_response :success
      token = css_select('input[name=file]').first['value']
      assert_match(/\A[0-9a-f]{32}\z/, token)
      assert_not File.exist?(public_path)

      owner = users(:other_user)
      staged_path = Rails.root.join('tmp', 'csv_imports', owner.id.to_s, "#{token}.csv")
      assert_equal File.binread(file.path), File.binread(staged_path)

      mapping = { file: token, import_to: 'projects', name: '0', description: '1' }
      login_as :admin_user
      assert_no_difference 'Project.count' do
        post :csv_import, params: mapping
      end
      assert_redirected_to import_data_path
      assert File.exist?(staged_path)

      login_as :other_user
      assert_difference 'Project.count', 1 do
        post :csv_import, params: mapping
      end
      assert_redirected_to import_data_path
      assert_equal 'Imported description', owner.projects.find_by!(name: 'Private import').description
      assert_not File.exist?(staged_path)

      assert_no_difference 'Project.count' do
        post :csv_import, params: mapping
      end
      assert flash[:error].present?
    end
  ensure
    FileUtils.rm_f(staged_path) if staged_path
    FileUtils.rm_f(public_path) if public_path
  end
end
