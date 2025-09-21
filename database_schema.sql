-- InvoicePay Database Schema for Supabase
-- Run this SQL in your Supabase SQL Editor

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    email TEXT NOT NULL,
    phone TEXT,
    name TEXT,
    gstin TEXT,
    gst_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create wallets table
CREATE TABLE IF NOT EXISTS wallets (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0.00,
    locked_amount DECIMAL(15,2) DEFAULT 0.00,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id)
);

-- Create transactions table
CREATE TABLE IF NOT EXISTS transactions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    sender_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    receiver_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    receiver_email TEXT,
    receiver_phone TEXT,
    amount DECIMAL(15,2) NOT NULL,
    description TEXT,
    type TEXT NOT NULL CHECK (type IN ('send', 'receive', 'request')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'cancelled')),
    upi_transaction_id TEXT,
    invoice_id UUID REFERENCES invoices(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create invoices table
CREATE TABLE IF NOT EXISTS invoices (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    transaction_id UUID REFERENCES transactions(id) ON DELETE CASCADE NOT NULL,
    sender_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    receiver_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    amount DECIMAL(15,2) NOT NULL,
    gst_amount DECIMAL(15,2) NOT NULL,
    total_amount DECIMAL(15,2) NOT NULL,
    gst_percentage TEXT NOT NULL,
    description TEXT,
    pdf_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('payment', 'request', 'invoice', 'system')),
    is_read BOOLEAN DEFAULT FALSE,
    data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_transactions_sender_id ON transactions(sender_id);
CREATE INDEX IF NOT EXISTS idx_transactions_receiver_id ON transactions(receiver_id);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_invoices_sender_id ON invoices(sender_id);
CREATE INDEX IF NOT EXISTS idx_invoices_receiver_id ON invoices(receiver_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_invoices_updated_at BEFORE UPDATE ON invoices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create RLS (Row Level Security) policies
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Wallets policies
CREATE POLICY "Users can view own wallet" ON wallets
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own wallet" ON wallets
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own wallet" ON wallets
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Transactions policies
CREATE POLICY "Users can view own transactions" ON transactions
    FOR SELECT USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

CREATE POLICY "Users can insert own transactions" ON transactions
    FOR INSERT WITH CHECK (auth.uid() = sender_id);

CREATE POLICY "Users can update own transactions" ON transactions
    FOR UPDATE USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

-- Invoices policies
CREATE POLICY "Users can view own invoices" ON invoices
    FOR SELECT USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

CREATE POLICY "Users can insert own invoices" ON invoices
    FOR INSERT WITH CHECK (auth.uid() = sender_id);

-- Notifications policies
CREATE POLICY "Users can view own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

-- Create function to automatically create wallet for new users
CREATE OR REPLACE FUNCTION create_wallet_for_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO wallets (user_id, balance, locked_amount)
    VALUES (NEW.id, 0.00, 0.00);
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to create wallet when profile is created
CREATE TRIGGER create_wallet_trigger
    AFTER INSERT ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION create_wallet_for_new_user();

-- Create function to generate invoice after successful transaction
CREATE OR REPLACE FUNCTION generate_invoice_after_transaction()
RETURNS TRIGGER AS $$
DECLARE
    gst_rate DECIMAL(5,2) := 18.00; -- Default GST rate
    gst_amount DECIMAL(15,2);
    total_amount DECIMAL(15,2);
BEGIN
    -- Only generate invoice for completed transactions
    IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
        -- Calculate GST (assuming 18% for business transactions)
        gst_amount := (NEW.amount * gst_rate) / 100;
        total_amount := NEW.amount + gst_amount;
        
        -- Insert invoice
        INSERT INTO invoices (
            transaction_id,
            sender_id,
            receiver_id,
            amount,
            gst_amount,
            total_amount,
            gst_percentage,
            description
        ) VALUES (
            NEW.id,
            NEW.sender_id,
            NEW.receiver_id,
            NEW.amount,
            gst_amount,
            total_amount,
            gst_rate::TEXT || '%',
            NEW.description
        );
        
        -- Update transaction with invoice_id
        UPDATE transactions 
        SET invoice_id = (
            SELECT id FROM invoices 
            WHERE transaction_id = NEW.id 
            ORDER BY created_at DESC 
            LIMIT 1
        )
        WHERE id = NEW.id;
    END IF;
    
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to generate invoice after transaction completion
CREATE TRIGGER generate_invoice_trigger
    AFTER UPDATE ON transactions
    FOR EACH ROW
    EXECUTE FUNCTION generate_invoice_after_transaction();

-- Create function to send notification for new transactions
CREATE OR REPLACE FUNCTION send_transaction_notification()
RETURNS TRIGGER AS $$
BEGIN
    -- Send notification to receiver
    IF NEW.receiver_id IS NOT NULL THEN
        INSERT INTO notifications (user_id, title, message, type, data)
        VALUES (
            NEW.receiver_id,
            CASE 
                WHEN NEW.type = 'send' THEN 'Payment Received'
                WHEN NEW.type = 'request' THEN 'Money Request'
                ELSE 'Transaction Update'
            END,
            CASE 
                WHEN NEW.type = 'send' THEN 'You received ₹' || NEW.amount || ' from ' || (SELECT name FROM profiles WHERE id = NEW.sender_id)
                WHEN NEW.type = 'request' THEN 'You have a money request of ₹' || NEW.amount || ' from ' || (SELECT name FROM profiles WHERE id = NEW.sender_id)
                ELSE 'Your transaction has been updated'
            END,
            NEW.type,
            jsonb_build_object(
                'transaction_id', NEW.id,
                'amount', NEW.amount,
                'sender_id', NEW.sender_id
            )
        );
    END IF;
    
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to send notifications for new transactions
CREATE TRIGGER send_transaction_notification_trigger
    AFTER INSERT ON transactions
    FOR EACH ROW
    EXECUTE FUNCTION send_transaction_notification();

-- Insert sample data (optional - for testing)
-- INSERT INTO profiles (id, email, name, gstin, gst_verified) VALUES
-- ('00000000-0000-0000-0000-000000000001', 'test@example.com', 'Test User', '22AAAAA0000A1Z5', true);

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
