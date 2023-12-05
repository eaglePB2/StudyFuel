<!-- Edit modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- Payment Details -->
                    <div class="mb-3">
                        <label for="edit_payment_details" class="form-label">Payment Details:</label>
                        <input type="text" id="edit_payment_details" name="edit_payment_details" class="form-control" disabled>
                    </div>

                    <!-- ID -->
                    <div class="mb-3">
                        <label for="edit_id" class="form-label">ID:</label>
                        <input type="text" id="edit_id" name="edit_id" class="form-control" disabled>
                    </div>

                    <!-- Bank ID -->
                    <div class="mb-3">
                        <label for="edit_bank_id" class="form-label">Bank ID:</label>
                        <input type="text" id="edit_bank_id" name="edit_bank_id" class="form-control">
                    </div>

                    <!-- Account Name -->
                    <div class="mb-3">
                        <label for="edit_account_name" class="form-label">Account Name:</label>
                        <input class="form-control" type="text" id="edit_account_name" name="edit_account_name" required>
                    </div>

                    <!-- Account No -->
                    <div class="mb-3">
                        <label for="edit_account_no" class="form-label">Account No:</label>
                        <input class="form-control" type="text" id="edit_account_no" name="edit_account_no" required>
                    </div>

                    <!-- User ID -->
                    <div class="mb-3">
                        <label for="edit_user_id" class="form-label">User ID:</label>
                        <input class="form-control" type="text" id="edit_user_id" name="edit_user_id" required>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label">Last Modified:</label>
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
