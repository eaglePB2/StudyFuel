<!-- Signup modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_id" class="form-label">Partner ID:</label>
                        <input type="text" id="edit_id" name="edit_id" class="form-control" disabled>
                    </div>

                    <!-- Name -->
                    <div class="mb-3">
                        <label for="edit_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="edit_name" name="edit_name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Header Image (file upload) -->
                    <div class="mb-3">
                        <label for="edit_header_image" class="form-label">Header Image:</label>
                        <input type="file" id="edit_header_image" name="edit_header_image" accept="image/*">
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="edit_tags" class="form-label">Tags:</label>
                        <input class="form-control" type="text" id="edit_tags" name="edit_tags">
                    </div>

                    <!-- Owner ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_owner_id" class="form-label">Busniness Name:</label>
                        <select class="form-control" id="edit_owner_id" name="edit_owner_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="101">Owner 1</option>
                            <option value="102">Owner 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    {{-- <!-- Business Hour ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_business_hour_id" class="form-label">Business Hour ID:</label>
                        <select class="form-control" id="edit_business_hour_id" name="edit_business_hour_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="201">Business Hour 1</option>
                            <option value="202">Business Hour 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Location ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_location_id" class="form-label">Location:</label>
                        <select class="form-control" id="edit_location_id" name="edit_location_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="301">Location 1</option>
                            <option value="302">Location 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Rating ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_rating_id" class="form-label">Rating:</label>
                        <select class="form-control" id="edit_rating_id" name="edit_rating_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="401">Rating 1</option>
                            <option value="402">Rating 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label">Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>


            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
