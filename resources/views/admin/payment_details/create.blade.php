<!-- Create Payment Details modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/create" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="id" class="form-label">ID:</label>
                        <input type="text" id="id" name="id" class="form-control" disabled>
                    </div>

                    <!-- Bank ID -->
                    <div class="mb-3">
                        <label for="bank_id" class="form-label">Bank ID:</label>
                        <input class="form-control" type="text" id="bank_id" name="bank_id" required>
                    </div>

                    <!-- Account Name -->
                    <div class="mb-3">
                        <label for="account_name" class="form-label">Account Name:</label>
                        <input class="form-control" type="text" id="account_name" name="account_name" required
                            placeholder="John Doe">
                    </div>

                    <!-- Account No -->
                    <div class="mb-3">
                        <label for="account_no" class="form-label">Account No:</label>
                        <input class="form-control" type="text" id="account_no" name="account_no" required>
                    </div>

                    <!-- User ID -->
                    <div class="mb-3">
                        <label for="user_id" class="form-label">User ID:</label>
                        <input class="form-control" type="text" id="user_id" name="user_id" required>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
