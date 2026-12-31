import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { env } from "../../config/environment";
import { HttpError } from "../../middleware/error.middleware";
import { UserModel, type UserDocument } from "./user.model";

const SALT_ROUNDS = 10;
const EMAIL_TAKEN = "Email is already registered";

export interface RegisterData {
  fullName: string;
  email: string;
  password: string;
  phone?: string;
}

/** Lists the fields to expose, so passwordHash can never leak. */
function toPublicUser(user: UserDocument) {
  return {
    id: user.id as string,
    fullName: user.fullName,
    email: user.email,
    phone: user.phone ?? null,
    role: user.role,
    isActive: user.isActive,
    createdAt: user.createdAt,
    updatedAt: user.updatedAt,
  };
}

export type PublicUser = ReturnType<typeof toPublicUser>;

function isDuplicateKeyError(error: unknown): boolean {
  return error instanceof Error && "code" in error && error.code === 11000;
}

export async function register(data: RegisterData): Promise<PublicUser> {
  if (await UserModel.exists({ email: data.email })) {
    throw new HttpError(409, EMAIL_TAKEN);
  }

  const passwordHash = await bcrypt.hash(data.password, SALT_ROUNDS);

  try {
    const user = await UserModel.create({
      fullName: data.fullName,
      email: data.email,
      phone: data.phone,
      passwordHash,
      role: "passenger",
    });
    return toPublicUser(user);
  } catch (error) {
    // Two simultaneous requests can both pass the check above.
    if (isDuplicateKeyError(error)) {
      throw new HttpError(409, EMAIL_TAKEN);
    }
    throw error;
  }
}

export async function login(
  email: string,
  password: string
): Promise<{ token: string; user: PublicUser }> {
  const user = await UserModel.findOne({ email }).select("+passwordHash");

  // Same message for both cases, so callers cannot probe for known emails.
  if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
    throw new HttpError(401, "Invalid email or password");
  }
  if (!user.isActive) {
    throw new HttpError(403, "This account is inactive");
  }

  const token = jwt.sign({ userId: user.id, role: user.role }, env.JWT_SECRET, {
    expiresIn: "7d",
  });
  return { token, user: toPublicUser(user) };
}

export async function getUserById(id: string): Promise<PublicUser> {
  const user = await UserModel.findById(id);
  if (!user) {
    throw new HttpError(404, "User not found");
  }
  return toPublicUser(user);
}
